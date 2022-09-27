#!/bin/bash
dir=$1
ls -1 $1|while read line; do
file=$(echo "${dir}/${line}")
./mt2xml.rb $file|java -jar ~/saxonica/SaxonHE10-8J/saxon-he-10.8.jar -xsl:mtef2tex.xsl -s:-|sed "s/}\\\\text{//g" > "${file}.tex"
done

