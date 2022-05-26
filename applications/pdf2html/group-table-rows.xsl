<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" indent="yes"/>
  <xsl:preserve-space elements="div span"/>
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="div[@data-alto-name='Page']">
    <div data-alto-name="{@data-alto-name}">
      <xsl:for-each-group select="*" group-starting-with="tr[not(local-name(preceding-sibling::*[1])='tr')]">
	<xsl:choose>
	  <xsl:when test="local-name(current-group()[1])='tr'"> 
	    <table data-alto-name="{local-name(current-group()[1])}">
	      <xsl:apply-templates select="current-group()"/>
	    </table>
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:apply-templates select="current-group()"/>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:for-each-group>
    </div>
  </xsl:template>
</xsl:stylesheet>
