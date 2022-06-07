PDFALTO="${HOME}/github/pdfalto/pdfalto"
SAXON="${HOME}/saxonica/SaxonHE10-8J/saxon-he-10.8.jar"
pdf=$1
xml=$(echo "${pdf}"|sed "s/[.]pdf/.xml/i")
$PDFALTO -noImage -fullFontName $pdf $xml
java -jar $SAXON -xsl:applications/pdf2html/PIPELINE.xsl $xml > /tmp/alto-out.html
brave-browser /tmp/alto-out.html

