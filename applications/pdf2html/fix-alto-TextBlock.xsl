<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xml" indent="yes"/>
  <xsl:preserve-space elements="*"/>
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="/|node()|*|@*" mode="block">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" mode="block"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="alto:Page">
    <xsl:param name="pgW" select="@WIDTH" />
    <xsl:param name="tW" select="max(//alto:TextBlock/@WIDTH)" />
    <xsl:param name="htW" select="(($tW)*0.5)" />
    <xsl:param name="cTB" select="count(descendant::alto:TextBlock)" />
    <xsl:param name="chTB" select="count(descendant::alto:TextBlock[((@WIDTH) &lt; ($htW)) and ((@WIDTH) &gt; (($htW)*0.3))])" />
    <xsl:param name="cols">
      <xsl:choose>
	<xsl:when test="($chTB*2) &gt; ($cTB)">
	  <xsl:text>2</xsl:text>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:text>1</xsl:text>
	</xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <xsl:copy>
      <xsl:attribute name="page-width" select="$pgW" />
      <xsl:attribute name="text-width" select="$tW" />
      <xsl:attribute name="text-blocks" select="$cTB" />
      <xsl:attribute name="half-text-blocks" select="$chTB" />
      <xsl:attribute name="columns" select="$cols"/>
      <xsl:apply-templates>
	<xsl:with-param name="columns" select="$cols"/>
      </xsl:apply-templates>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="alto:PrintSpace">
    <xsl:param name="columns" />
    <xsl:copy>
      <xsl:choose>
	<xsl:when test="($columns) = 1">
	  <xsl:for-each-group select="*" group-starting-with="*[not(preceding-sibling::*[1]) 
                                                              or (@HPOS) &lt; (preceding-sibling::*[1]/@HPOS) + (preceding-sibling::*[1]/@WIDTH) - 12]">
	    <TextBlock HPOS="{current-group()[1]/@HPOS}" WIDTH="{current-group()[1]/@WIDTH}" pHPOS="{(preceding-sibling::*[1]/@HPOS) + (preceding-sibling::*[1]/@WIDTH)}">
	      <xsl:apply-templates select="current-group()" mode="block"/>
	    </TextBlock>
	  </xsl:for-each-group>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:apply-templates />
	</xsl:otherwise>
      </xsl:choose>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="alto:TextBlock" mode="block">
    <xsl:apply-templates mode="block"/>
  </xsl:template>
</xsl:stylesheet>
