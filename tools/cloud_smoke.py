#!/usr/bin/env python3
"""Verify one deployment on the authorized Serverpod Cloud host."""

import argparse
import base64
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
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
        finally:
            args.out.write_text(json.dumps({'origin': args.base, 'expectedCommit': args.commit,
                'time': datetime.now(timezone.utc).isoformat(), 'checks': checks}, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
