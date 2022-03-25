#!/bin/bash
#A docx splitter preprocessor shell script for XSweet pipeline

DOCXMLDIR=$1
TOC="${DOCXMLDIR}/word/toc.xml"
DOCXSPLITTER="."
java -jar ~/saxonica/Saxon-HE-9.8.0-12.jar -xsl:$DOCXSPLITTER/split-for-xsweet.xsl -s:$DOCXMLDIR/word/document.xml -o:$TOC
SPLITFILES=$(cat $TOC|grep -oP "<file>[^<>]+<"|sed "s/<file>//"|tr -d "<")
for DOCi in $SPLITFILES; do
    N=$(echo "${DOCi}"|grep -oP "[0-9]+")
# Call XSweet Pipeline here:    
    echo "splitter_execute_chain.sh DOCXDIR:${DOCXMLDIR} N:${N}"
done
