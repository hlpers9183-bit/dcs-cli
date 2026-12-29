#!/bin/sh

# SPDX-License-Identifier: MIT

set -e -u

PYTHONPATH="${0%/*}/.." python3 - <<'PY'
import os
import sys
from unittest import mock

from lib import cli

cases = [
    # NO_COLOR, terminal, arguments, expected output
    (None, True, [], cli.colors),
    ('', True, [], cli.colors),
    ('0', True, [], cli.somber),
    ('1', True, ['--color=auto'], cli.somber),
    ('1', False, ['--color=always'], cli.colors),
    (None, True, ['--color=never'], cli.somber),
    (None, False, [], cli.somber),
]
print(f'1..{len(cases)}')
for i, (value, tty, args, expected) in enumerate(cases, 1):
    with mock.patch.dict(os.environ):
        if value is None:
            os.environ.pop('NO_COLOR', None)
        else:
            os.environ['NO_COLOR'] = value
        with mock.patch.object(sys, 'argv', ['dcs-cli', *args, 'test']), \
                mock.patch.object(sys.stdout, 'isatty', return_value=tty), \
                mock.patch.object(cli.pager, 'autopager'), \
                mock.patch.object(cli, 'send_query') as send:
            cli.xmain()
            output = send.call_args[0][0].output
        result = 'ok' if output is expected else 'not ok'
        print(f'{result} {i} - NO_COLOR={value!r} tty={tty} {args}')

PY

# vim:ts=4 sts=4 sw=4 et ft=sh
