# Makefile for cadenza
# Common entry points:
#   make install   - install R package locally
#   make test      - run testthat suite
#   make check     - R CMD check
#   make report    - render analysis/report.qmd to HTML in _site/
#   make site      - install + report (full reproducible build)
#   make preview   - live preview of the Quarto report
#   make clean     - remove generated artefacts

R       ?= Rscript
QUARTO  ?= quarto
PKG     := cadenza
REPORT  := analysis/report.qmd
SITE    := _site

.PHONY: all install test check report site preview clean

all: site

install:
	$(R) -e 'if (!requireNamespace("devtools", quietly = TRUE)) install.packages("devtools", repos = "https://cloud.r-project.org"); devtools::install(".", upgrade = FALSE)'

test:
	$(R) -e 'devtools::test()'

check:
	$(R) -e 'devtools::check(error_on = "warning")'

report: install
	mkdir -p $(SITE)
	$(QUARTO) render $(REPORT) --output-dir ../$(SITE)
	@echo "Report rendered to $(SITE)/"

site: report
	@echo "Site ready in $(SITE)/ - publishable to GitHub Pages."

preview:
	$(QUARTO) preview $(REPORT) --port 4848 --host 0.0.0.0

clean:
	rm -rf $(SITE) analysis/report_files analysis/.quarto
