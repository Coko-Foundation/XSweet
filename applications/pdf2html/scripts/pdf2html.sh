#!/bin/bash
PDFALTO="${HOME}/github/pdfalto/pdfalto"
SAXON="../../XSweet-wax2/XSweet/lib/SaxonHE10-3J/saxon-he-10.3.jar"
pdf=$1
json=$(echo "${pdf}"|grep -oP "[^\/]+$"|sed "s/[.]pdf/_data.json/i")
## Install sciencebeam-parser
## see: https://gitlab.coko.foundation/sciencebeam/sciencebeam-parser
curl --fail --show-error --output "${json}" --form "file=@/home/skv/gitlab/sciencebeam-example-data/examples-of/corresponding-author/468652v1.pdf" --silent "http://172.17.0.2:8070/api/models/header?first_page=1&last_page=1&output_format=json"
xml=$(echo "${pdf}"|grep -oP "[^\/]+$"|sed "s/[.]pdf/.xml/i")
echo "xml:${xml}"
html=$(echo "${xml}"|sed "s/[.]xml/.html/i")
echo "html:${html}"
mkdir /tmp/alto-out/
$PDFALTO -noImage -fullFontName $pdf /tmp/alto-out/$xml
java -jar $SAXON -xsl:applications/pdf2html/PIPELINE.xsl /tmp/alto-out/$xml > /tmp/alto-out/$html
brave-browser /tmp/alto-out/$html

