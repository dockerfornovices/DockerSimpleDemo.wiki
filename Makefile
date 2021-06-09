PROJECT:=WorkBook
CURRENT_BRANCH=master
IMAGE_DIR := images

PLANTUML_IMAGES := ${patsubst %.plantuml, %.png, ${wildcard $(IMAGE_DIR)/*.plantuml}}

${info PLANTUML_IMAGES = $(PLANTUML_IMAGES)}

WIKI_URL := https://github.com/alecthegeek/DockerSimpleDemo/wiki


PANDOC_FLAGS := --number-sections --standalone -f markdown+startnum+smart+yaml_metadata_block --filter pandoc-fignos
PANDOC_MD_FLAGS := $(PANDOC_FLAGS) -t gfm --template=_template.markdown
DOCUMENTCLASS := article
PANDOC_PDF_FLAGS := $(PANDOC_FLAGS) -V documentclass=$(DOCUMENTCLASS) --toc --resource-path=$(IMAGE_DIR)
# PANDOC_WORD_FLAGS := $(PANDOC_FLAGS) -V documentclass=$(DOCUMENTCLASS) --resource-path=$(IMAGE_DIR)  --reference-doc=custom-reference.docx --toc
PANDOC_WORD_FLAGS := $(PANDOC_FLAGS) -V documentclass=$(DOCUMENTCLASS) --resource-path=.:$(IMAGE_DIR) --toc


.SUFFIXES:
.PHONY: clean all wc pdf html plain pmd wiki preview publish docx

ifeq ("$(OS)","Windows_NT")  # from env
  ${error Windows not supported}
else
  UNAME_O := ${shell uname -s}
  ifneq (,${findstring Linux,$(UNAME_O)})
    OPEN:=/usr/bin/xdg-open
  else ifneq (,${findstring Darwin,$(UNAME_O)})
    OPEN:=/usr/bin/open
  else
    ${error $(UNAME_O) not supported}
  endif
endif

THISMAKEFILE := $(lastword $(MAKEFILE_LIST))

all: pdf html md docx

word: workbook/$(PROJECT).docx  $(THISMAKEFILE)
wiki: workbook/$(PROJECT).md workbook/_Sidebar.md
publish: wiki docx
	git commit -m "About to publish"
	git push
	cp workbook/$(PROJECT).docx $(HOME)/windows-home/personal/G-Drive/DockerSimpleDemo/

workbook/WorkBook.md: workbook/WorkBook.pmd
workbook/WorkBook.pmd: workbook/WorkBook.m4

clean:
	@-rm -vf workbook/PROJECT).{pdf,html,pmd,docx} article/$(PROJECT).md images/toolsInUse2PDF.png images/toolsInUse2GitHub.png

# Create a Pandoc markdown file by running m4
%.pmd: %.m4 $(THISMAKEFILE)
	m4 -P $< > $@

workbook/$(PROJECT).pmd: workbook/$(PROJECT).m4 $(PLANTUML_IMAGES)

$(IMAGE_DIR)/%.png : $(IMAGE_DIR)/%.plantuml
	docker container run -it --rm --mount type=bind,src=${PWD},target=/work registry.gitlab.com/alecthegeek/plantuml:latest $<


wc: workbook/$(PROJECT).md
	@echo Word count: $$(pandoc $(PANDOC_FLAGS) -t plain  $< | wc -w)

plain: workbook/$(PROJECT).txt

docx: workbook/$(PROJECT).docx

md: workbook/$(PROJECT).md

workbook/$(PROJECT).txt: workbook/$(PROJECT).md
	pandoc $(PANDOC_FLAGS) -t plain $< -o $@

workbook/$(PROJECT).docx: workbook/$(PROJECT).pmd $(THISMAKEFILE)
	pandoc $(PANDOC_WORD_FLAGS) $< -o $@

# Create a PDF from Pandoc Markdown file
workbook/$(PROJECT).pdf: workbook/$(PROJECT).pmd $(THISMAKEFILE) 
	pandoc $(PANDOC_PDF_FLAGS) $< -o $@

# Create a GitHub markdown file by running Pandoc
workbook/$(PROJECT).md: workbook/$(PROJECT).pmd $(THISMAKEFILE)
	pandoc $(PANDOC_MD_FLAGS) -o $@ $<
	git add $@

# If main artcle updated regen the TOC
workbook/_Sidebar.md: workbook/$(PROJECT).md
	./node_modules/.bin/markdown-toc --no-firsth1 $< > $@
	git add $@

preview: wiki
	-git commit -m "Committed for preview"
	-docker container rm -f gollum
	-docker run --rm -dp 8080:8080 --name gollum --mount type=bind,source="${PWD}",destination="/wiki" adtac/gollum-alpine
	$(OPEN) http://localhost:8080/workbook/WorkBook  &

