PDFALTO="${HOME}/github/pdfalto/pdfalto"
SAXON="${HOME}/saxonica/SaxonHE10-8J/saxon-he-10.8.jar"
pdf=$1
xml=$(echo "${pdf}"|grep -oP "[^\/]+$"|sed "s/[.]pdf/.xml/i")
echo "xml:${xml}"
html=$(echo "${xml}"|sed "s/[.]xml/.html/i")
echo "html:${html}"
mkdir /tmp/alto-out/
$PDFALTO -noImage -fullFontName $pdf /tmp/alto-out/$xml
java -jar $SAXON -xsl:applications/pdf2html/PIPELINE.xsl /tmp/alto-out/$xml > /tmp/alto-out/$html
brave-browser /tmp/alto-out/$html

