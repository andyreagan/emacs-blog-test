#!/bin/bash
rm -f ~/.org-timestamps/testblog.cache
/Applications/Emacs.app/Contents/MacOS/Emacs -Q --batch -l test-init.el --eval '(org-publish-project "testblog")'
python3 -m http.server
