#!/bin/sh
echo $PWD
# Directory of script
DIRECTORY=$(cd `dirname $0` && pwd)

# Modified from https://gitlab.coko.foundation/XSweet/XSweet_runner_scripts/raw/master/execute_chain.sh

# For producing HTML5 outputs via XSweet XSLT from sources extracted from .docx (Office Open XML)

# is any short identifier
TEMP=$1

XSWEET=$(find ${DIRECTORY}/.. -maxdepth 1  -name "XSweet*" -print -quit)
# TYPESCRIPT=$(find ${DIRECTORY}/.. -maxdepth 1  -name 'editoria_typescript*' -print -quit)
# HTMLEVATOR=$(find ${DIRECTORY}/.. -maxdepth 1  -name 'HTMLevator*' -print -quit)

SAXONDIR=$(find ${DIRECTORY}/.. -maxdepth 1  -name 'saxon' -print -quit)

echo $XSWEET
# echo $TYPESCRIPT
# echo $HTMLEVATOR

# Note Saxon is included with this distribution, qv for license.
saxonHE="java -jar ${SAXONDIR}/saxon-he-10.3.jar"  # SaxonHE (XSLT 3.0 processor)

# EXTRACTION
PIPELINE="${XSWEET}/applications/PIPELINE.xsl"                       # "Extraction" stylesheet

XMLTOHTML5="${XSWEET}/applications/html-polish/html5-serialize.xsl"


$saxonHE -threads:10 -xsl:$PIPELINE -s:$TEMP/word/document.xml -o:$TEMP/outputs/PIPELINED.xhtml

if [ $? -eq 0 ]
then
  echo "Made PIPELINED.xhtml"
else
  echo "There was an error converting the document." >&2
  exit 1
fi

#This calls the mathtype in ruby to convert binary wmf files binary files
#mtef2tex.rb is the ruby script to convert wmf files to latex codes which 
#uses mtef2tex.xsl convert the mtef xml's to latex code

ruby $XSWEET/applications/math/mtef/mtef2tex.rb $TEMP $SAXONDIR/saxon-he-10.3.jar $XSWEET/applications/math/mtef/mtef2tex.xsl

TEXINTOHTML="${XSWEET}/applications/math/mtef/inject-tex2html.xsl"

#`inject-tex2html.xsl` is used to inject the latex codes to the PIPELINED.xhtml
$saxonHE -threads:8 -xsl:$TEXINTOHTML -s:$TEMP/outputs/PIPELINED.xhtml -o:$TEMP/outputs/PIPELINED.xhtml

$saxonHE -threads:5 -xsl:$XMLTOHTML5 -s:$TEMP/outputs/PIPELINED.xhtml -o:$TEMP/outputs/HTML5.html

if [ $? -eq 0 ]
then
  echo "Made HTML5.html"
  exit 0
else
  echo "There was an error converting the document." >&2
  exit 1
fi