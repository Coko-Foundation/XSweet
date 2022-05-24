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
  <xsl:template match="span[@data-alto-name='TextLine']">
    <!--span data-alto-name="TextLine"-->
    <xsl:for-each-group select="*" group-ending-with="*[not(@class=following-sibling::*[1]/@class)]">
      <span class="{current-group()[1]/@class}" data-alto-name="group">
	<xsl:if test="@font-style">
	  <xsl:attribute name="font-style">
	    <xsl:value-of select="@font-style"/>
	  </xsl:attribute>
	</xsl:if>
	<xsl:apply-templates select="current-group()"/>
      </span>
    </xsl:for-each-group>
    <!--/span-->
  </xsl:template>
  <xsl:template match="div[@data-alto-name='Page']">
    <div data-alto-name="{@data-alto-name}">
      <xsl:for-each-group select="*" group-starting-with="*[local-name(.)='tr' and not(local-name(preceding-sibling::*[1])='tr')]">
	<div data-alto-name="table-group">
	  <xsl:apply-templates select="current-group()"/>
	</div>
      </xsl:for-each-group>
    </div>
  </xsl:template>
  <xsl:template match="span[@data-alto-name='String' or @data-alto-name='SP']">
    <xsl:apply-templates />
  </xsl:template>
</xsl:stylesheet>
