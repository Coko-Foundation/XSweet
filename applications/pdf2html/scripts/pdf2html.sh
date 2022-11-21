#!/bin/bash
SAXON="../../XSweet-wax2/XSweet/lib/SaxonHE10-3J/saxon-he-10.3.jar"
pdf=$1
col=$2
## Install sciencebeam-parser (see: https://gitlab.coko.foundation/sciencebeam/sciencebeam-parser) using below commands:
## docker pull elifesciences/sciencebeam-parser
## docker run --rm  -p 8070:8070 elifesciences/sciencebeam-parser
mkdir /tmp/sciencebeam-data
cp applications/pdf2html/scripts/scb-data/response.json /tmp/sciencebeam-data/ 
json=/tmp/sciencebeam-data/response.json
curl --fail --show-error --output "${json}" --form "file=@${pdf}" --silent "http://172.17.0.2:8070/api/models/header?first_page=1&last_page=1&output_format=json"
xml=$(echo "${pdf}"|grep -oP "[^\/]+$"|sed "s/[.]pdf/.xml/i")
echo "xml:${xml}"
html=$(echo "${xml}"|sed "s/[.]xml/.html/i")
echo "html:${html}"
mkdir /tmp/alto-out/
#pdfalto version 0.4
#curl --fail --show-error --form "file=@${pdf};filename=${pdf}" --silent "http://172.17.0.2:8070/api/pdfalto"
#pdfalto version 0.5
pdfalto -fullFontName -noLineNumbers $pdf /tmp/alto-out/$xml
java -jar $SAXON -xsl:applications/pdf2html/PIPELINE.xsl col=$col -s:/tmp/alto-out/$xml > /tmp/alto-out/$html
brave-browser /tmp/alto-out/$html

