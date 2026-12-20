#!/usr/bin/env python3
"""Verify one deployment on the authorized Serverpod Cloud host."""

import argparse
import base64
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import subprocess
import time
from urllib.error import HTTPError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base', required=True)
    parser.add_argument('--commit', required=True)
    parser.add_argument('--out', type=Path, required=True)
    parser.add_argument('--cloud-cli', type=Path, help='Path to the authenticated scloud executable for managed bucket checks')
    args = parser.parse_args()
    url = urlsplit(args.base)
    if not (url.scheme == 'https' and url.hostname and url.hostname.endswith('.serverpod.space')
            and not url.username and url.port in (None, 443) and url.path in ('', '/')
            and not url.query and not url.fragment):
        parser.error('The base must be the project HTTPS origin on serverpod.space')
    if not re.fullmatch(r'[a-f0-9]{40}', args.commit):
        parser.error('Use the full published Git commit SHA')
    curator = os.environ.get('NISHAAN_PRODUCTION_CURATOR_KEY')
    if not curator:
        parser.error('Set NISHAAN_PRODUCTION_CURATOR_KEY in this process environment')

    opener = build_opener(NoRedirect())
    checks = []
    def check(passed, label):
        checks.append({'check': label, 'passed': bool(passed)})
        if not passed:
            raise RuntimeError(label)

    def request(endpoint, method='GET', payload=None, token=None, moderator=False, as_bytes=False):
        headers = {'Accept': 'application/json'}
        if token:
            headers['X-Task-Token'] = token
        if moderator:
            headers['X-Curator-Key'] = curator
        if payload is not None:
            headers['Content-Type'] = 'application/json'
        req = Request(args.base.rstrip('/') + endpoint, method=method, headers=headers,
                      data=json.dumps(payload).encode() if payload is not None else None)
        try:
            response = opener.open(req, timeout=20)
        except HTTPError as error:
            return error.code, None
        with response:
            data = response.read(1500000)
            return response.status, data if as_bytes else json.loads(data)

    def storage_paths(story_id):
        if not re.fullmatch(r'[A-Za-z0-9_-]{12,60}', story_id):
            raise RuntimeError('Unexpected test story identity')
        env = {name: value for name, value in os.environ.items()
               if name != 'NISHAAN_PRODUCTION_CURATOR_KEY'}
        result = subprocess.run([str(args.cloud_cli.resolve()), 'storage', 'file', 'list', 'private',
            'community/' + story_id, '--project', url.hostname.removesuffix('.serverpod.space')],
            env=env, capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=30)
        check(result.returncode == 0, 'Authenticated managed-private-storage query')
        return result.stdout

    task_token = story_id = None
    try:
        status, health = request('/api/health')
        check(status == 200 and health.get('databaseReady') is True and health.get('runMode') == 'production',
              'HTTPS, production mode and migrated PostgreSQL')
        check(health.get('releaseCommit') == args.commit, 'Release stamp matches the public commit')
        status, created = request('/api/tasks', 'POST', {
            'region': 'chandigarh', 'goal': 'Find Chandigarh architecture with the UNESCO inscription citation.',
            'mode': 'live', 'radius': 5000, 'useAi': False, 'simulateFailure': False,
        })
        check(status == 201, 'Live research accepted')
        task_id, task_token = created['taskKey'], created['token']
        deadline = time.monotonic() + 90
        while True:
            status, task = request('/api/tasks/' + task_id, token=task_token)
            if status != 200:
                check(False, 'Owned task readable')
            if task['status'] not in ('queued', 'running') or time.monotonic() >= deadline:
                break
            time.sleep(2)
        live = [card for card in task['results'] if card['sourceMode'] in
                ('live', 'wikipedia_only', 'institutional_live')]
        check(task['status'] == 'awaiting_approval' and live, 'Real upstream research reached approval')
        status, approved = request('/api/tasks/' + task_id + '/approve', 'POST', {'confirm': True}, token=task_token)
        check(status == 200 and approved['status'] == 'completed', 'Approval and persisted-card read-back')
        fixtures = Path(__file__).resolve().parents[1] / 'nishaan_server/test/fixtures'
        photo = base64.b64encode((fixtures / 'synthetic_photo.jpg').read_bytes()).decode()
        audio = base64.b64encode((fixtures / 'synthetic_tone.wav').read_bytes()).decode()
        card = live[0]
        status, result = request('/api/contributions', 'POST', {
            'taskKey': task_id, 'qid': card['qid'], 'text': 'Synthetic release verification entry for withdrawal.',
            'sourceUrl': card['source'], 'consent': True, 'photoBase64': photo,
            'photoAlt': 'Synthetic pavilion', 'audioBase64': audio, 'audioTranscript': 'Synthetic test tone.',
        }, token=task_token)
        if status == 201:
            story_id = result['story']['storyKey']
        check(story_id and result['story']['reviewStatus'] == 'pending', 'Synthetic contribution held for review')
        if args.cloud_cli:
            objects = storage_paths(story_id)
            check(all(name in objects for name in ('photo.jpg', 'voice.wav')), 'Cloud managed private bucket contains both objects')
        for endpoint in ('/api/media/', '/api/audio/'):
            check(request(endpoint + story_id, as_bytes=True)[0] == 404, 'Pending ' + endpoint + ' remains private')
            check(request(endpoint + story_id, moderator=True, as_bytes=True)[0] == 200, 'Moderator reads ' + endpoint)
        status, reviewed = request('/api/moderation/' + story_id, 'POST', {'approve': True}, moderator=True)
        check(status == 200 and reviewed['story']['reviewStatus'] == 'approved', 'Moderator approval read-back')
        for endpoint in ('/api/media/', '/api/audio/'):
            check(request(endpoint + story_id, as_bytes=True)[0] == 200, 'Approved ' + endpoint + ' is public')
    finally:
        try:
            if story_id and task_token:
                status, withdrawn = request('/api/contributions/' + story_id, 'DELETE', token=task_token)
                check(status == 200 and withdrawn.get('withdrawn') and withdrawn.get('mediaDeleted'),
                      'Owner withdrawal and underlying media deletion')
                for endpoint in ('/api/media/', '/api/audio/'):
                    check(request(endpoint + story_id, as_bytes=True)[0] == 404, 'Withdrawn ' + endpoint + ' is unavailable')
                if args.cloud_cli:
                    objects = storage_paths(story_id)
                    check(all(name not in objects for name in ('photo.jpg', 'voice.wav')), 'Cloud managed private bucket no longer contains the withdrawn objects')
        finally:
            args.out.write_text(json.dumps({'origin': args.base, 'expectedCommit': args.commit,
                'time': datetime.now(timezone.utc).isoformat(), 'checks': checks}, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
