#!/bin/bash
#A docx splitter preprocessor shell script for XSweet pipeline

DOCXMLDIR=$1
TOC="${DOCXMLDIR}/word/toc.xml"
DOCXSPLITTER="../"
SAXONHE="java -jar ../../../../../saxonica/Saxon-HE-9.8.0-12.jar"
$SAXONHE -xsl:$DOCXSPLITTER/split-for-xsweet.xsl -s:$DOCXMLDIR/word/document.xml -o:$TOC
SPLITFILES=$(cat $TOC|grep -oP "<file>[^<>]+<"|sed "s/<file>//"|tr -d "<")
for DOCi in $SPLITFILES; do
    N=$(echo "${DOCi}"|grep -oP "[0-9]+")
    # Call XSweet Pipeline here:
    echo "${DOCXMLDIR}/word/document${N}.xml"
    #$SAXONHE -xsl:../../PIPELINE.xsl -s:$DOCXMLDIR/word/document$N.xml -o:$DOCXMLDIR/word/document$N.html
    $SAXONHE -xsl:../../NEW-PIPELINE.xsl -s:$DOCXMLDIR/word/document$N.xml -o:$DOCXMLDIR/word/document$N.html
done
