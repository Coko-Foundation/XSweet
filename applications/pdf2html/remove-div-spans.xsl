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
  <xsl:template match="div[count(span) = 1]">
    <div data-alto-name="{@data-alto-name}" class="{span/@class}">
	<xsl:if test="span/@font-style">
	  <xsl:attribute name="font-style">
	    <xsl:value-of select="span/@font-style"/>
	  </xsl:attribute>
	</xsl:if>
      <xsl:apply-templates />
    </div>
  </xsl:template>
  <xsl:template match="span[count(../span) = 1 or (@data-alto-name='group' and ../@data-alto-name='group')]">
    <xsl:apply-templates />
    <xsl:text>&#x20;</xsl:text>
  </xsl:template>
</xsl:stylesheet>
