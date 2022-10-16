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
  <xsl:template match="/|node()|*|@*" mode="math">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*"  mode="math"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="div[@data-alto-name='Page']">
    <div data-alto-name="{@data-alto-name}" page-width="{@page-width}" text-width="{@text-width}" columns="{@columns}">
      <xsl:for-each-group select="*" group-adjacent="boolean(self::tr)">
	<xsl:choose>
	  <xsl:when test="local-name(current-group()[1])='tr'
			  and count(current-group()[self::tr]) &gt; 2
			  and not(matches(current-group()[1],'[=]'))"> 
	    <table data-alto-name="{local-name(current-group()[1])}">
	      <xsl:if test="current-group()[1]/@class">
		<xsl:attribute name="class">
		  <xsl:value-of select="current-group()[1]/@class" />
		</xsl:attribute>
	      </xsl:if>
	      <xsl:apply-templates select="current-group()"/>
	    </table>
	  </xsl:when>
	  <xsl:when test="local-name(current-group()[1])='tr'">
	    <div data-alto-mode="math" data-alto-name="{local-name(current-group()[1])}" count="{count(current-group()[self::tr])}">
	      <xsl:apply-templates select="current-group()" mode="math"/>
	    </div>
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:apply-templates select="current-group()"/>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:for-each-group>
    </div>
  </xsl:template>
  <xsl:template match="tr" mode="math">
    <div>
      <xsl:apply-templates select="node()|@*" mode="math"/>
    </div>
  </xsl:template>
  <xsl:template match="td" mode="math">
    <span>
      <xsl:apply-templates select="node()|@*" mode="math"/>
    </span>
  </xsl:template>
</xsl:stylesheet>
