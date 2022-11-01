<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" />
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <!--square-bracketed numbers as hyperlinks-->
  <xsl:template match="span[matches(.,'^\[[0-9]+\]')]">
    <xsl:variable name="bib" select="replace(.,'^\[([0-9]+)\].*$','$1')" />
    <a href="#bib{$bib}">
      <xsl:apply-templates />
    </a>
  </xsl:template>
  <xsl:template match="span[ancestor::div[1]/preceding-sibling::*[matches(.,'^References')]
		            and matches(.,'^[0-9]+[.]?$')]">
    <xsl:variable name="bib" select="replace(.,'^([0-9]+)[.]?$','$1')" />
    <a name="bib{$bib}">
      <xsl:apply-templates />
    </a>
  </xsl:template>
  <!--simple name and date as hyperlinks-->
  <xsl:template match="span[matches(.,'^\p{Lu}\p{Ll}+,?$')
		            and following-sibling::*[1][.=' ']
		            and following-sibling::*[2][matches(.,'^(\(?(18|19|20|21)([0-9]{2})\)?|et)$')]
			    and not(ancestor::div[1]/preceding-sibling::*[matches(.,'^References')])
			    ]">
    <xsl:variable name="name" select="replace(.,',$','')" />
    <xsl:variable name="date" select="replace(following-sibling::*[2],'^\(?(18|19|20|21)([0-9]{2})\)?$','$1$2')" />
    <a href="#bib{$name}{$date}">
      <xsl:apply-templates />
    </a>
  </xsl:template>


</xsl:stylesheet>
