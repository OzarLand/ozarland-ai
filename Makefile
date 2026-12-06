# Build and check OzarLand AI (https://ai.ozarland.com/).
#
#   make docs-deps     install the pinned build dependencies
#   make docs-build    strict build into site/: broken links or anchors fail
#   make docs-serve    live preview on http://localhost:8000/
#   make docs-clean    remove what the build writes
#
# Python: `python3` from PATH, or .venv/bin/python when .venv exists.

VENV ?= .venv
ifneq ($(wildcard $(VENV)/bin/python),)
PYTHON ?= $(VENV)/bin/python
else
PYTHON ?= python3
endif

DEV_ADDR ?= localhost:8000
# The local Markdown extension (tools/portal_mdx).
export PYTHONPATH := $(CURDIR)/tools

.PHONY: docs-deps docs-build docs-serve docs-clean

# Needs the network: PyPI, then the pinned Mermaid bundle (not committed;
# tools/site/fetch_vendor.py checks its digest, as in OzarLand Academy).
docs-deps:
	$(PYTHON) -m pip install --requirement requirements-docs.txt
	$(PYTHON) tools/site/fetch_vendor.py

docs-build:
	$(PYTHON) tools/site/fetch_vendor.py
	$(PYTHON) -m zensical build --clean --strict

docs-serve:
	$(PYTHON) -m zensical serve --dev-addr $(DEV_ADDR)

docs-clean:
	rm -rf site .cache
