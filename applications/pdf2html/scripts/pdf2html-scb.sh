#!/bin/bash
SAXON="../../XSweet-wax2/XSweet/lib/SaxonHE10-3J/saxon-he-10.3.jar"
pdf=$1
## Install sciencebeam-parser
## see: https://gitlab.coko.foundation/sciencebeam/sciencebeam-parser
xml=$(echo "${pdf}"|grep -oP "[^\/]+$"|sed "s/[.]pdf/.xml/i")
echo "xml:${xml}"
html=$(echo "${xml}"|sed "s/[.]xml/.html/i")
echo "html:${html}"
mkdir /tmp/alto-out/
curl --fail --show-error --form "file=@${pdf};filename=${pdf}" --silent "http://172.17.0.2:8070//api/convert"|java -jar $SAXON -xsl:applications/pdf2html/tei2html.xsl -s:- > /tmp/alto-out/$html
brave-browser /tmp/alto-out/$html

