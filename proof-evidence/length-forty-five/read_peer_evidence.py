import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys


repo = 'lean4human/L4H-20261224-111735-9568-PfoertnerEqualSquareSumProgressionMinima'
manifest = json.loads(Path(__file__).with_name('sources.json').read_text())
destination = Path(sys.argv[1])
comments = {}
for name, (comment, digest) in manifest.items():
    if comment not in comments:
        comments[comment] = json.loads(subprocess.check_output([
            'gh', 'api', f'repos/{repo}/issues/comments/{comment}',
        ]))
    record = comments[comment]
    if record['user']['login'] != 'AlyciaBHZ':
        raise ValueError(f'Unexpected author on comment {comment}')
    if name.endswith('.lean'):
        pattern = r'\*\*' + re.escape(name) + r'\*\*\s*```lean\n(.*?)\n```'
    else:
        pattern = r'```cpp\n(.*?)\n```'
    match = re.search(pattern, record['body'], re.S)
    if match is None:
        raise ValueError(f'Source block for {name} is missing')
    source = (match[1].rstrip() + '\n').encode()
    if hashlib.sha256(source).hexdigest() != digest:
        raise ValueError(f'Source digest does not match for {name}')
    (destination / name).write_bytes(source)
