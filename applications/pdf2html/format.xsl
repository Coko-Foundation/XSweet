<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:import href="auto-tag.xsl" />
  <xsl:output method="xhtml" />
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="span">
    <xsl:apply-templates />
    <!--xsl:text>&#x20;</xsl:text-->
  </xsl:template>
  <xsl:template match="span[count(*) = 0
                            and (count(../span) &gt; 1 or boolean(..[self::td]))
                            and @font-style
                            and not(@class=ancestor::div[1]/@class)
			    ]">
    <xsl:choose>
      <xsl:when test="@font-style='bold' or @family-style='bold'">
	<b><xsl:apply-templates /></b>
      </xsl:when>
      <xsl:when test="@font-style='italics' or @family-style='italic'">
	<i><xsl:apply-templates /></i>
      </xsl:when>
      <xsl:when test="@font-style='bold italics'">
	<b><i><xsl:apply-templates /></i></b>
      </xsl:when>
      <xsl:when test="@font-style='superscript'">
	<sup><xsl:apply-templates /></sup>
      </xsl:when>
      <xsl:when test="@font-style='subscript'">
	<sub><xsl:apply-templates /></sub>
      </xsl:when>
      <xsl:otherwise>
	<xsl:apply-templates />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="trx">
    <xsl:for-each-group select="*" group-starting-with="td[not(@pHPOS) 
							   or (@HPOS) &lt; (@pHPOS)+5]">
      <tr>
	<xsl:apply-templates select="current-group()" />
      </tr>
    </xsl:for-each-group>
  </xsl:template>
  <xsl:template match="div[@data-alto-name='TextBlock'
                       and string-length(.) &lt; 100]">
    <xsl:param name="lfz" select="descendant::span[@font-style or @family-style][1]" />
    <xsl:param name="maxfs" select="max(//span[@font-size]/@font-size)" />
    <xsl:param name="smaxfs" select="max(//span[(@font-size*1.0) &lt; ($maxfs*1.0)]/@font-size)" />
    <xsl:param name="tmaxfs" select="max(//span[(@font-size*1.0) &lt; ($smaxfs*1.0)]/@font-size)" />
    <xsl:param name="fmaxfs" select="max(//span[(@font-size*1.0) &lt; ($tmaxfs*1.0)]/@font-size)" />
    <xsl:param name="ename">
      <xsl:choose>
	<xsl:when test="matches(.,'^\s*[0-9]+[.]?\s.{3,}')
                        and string-length(.) &lt; 100
                        and ($lfz/@font-style='bold' or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))">
	  <xsl:text>h2</xsl:text>
	</xsl:when>
	<xsl:when test="matches(.,'^\s*[0-9]+[.][0-9]+\s.{3,}')
                        and string-length(.) &lt; 100
			and ($lfz/@font-style='bold'  or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))
			">
	  <xsl:text>h3</xsl:text>
	</xsl:when>
	<xsl:when test="matches(.,'^\s*[0-9]+[.][0-9]+[.][0-9]+\s.{3,}')
                        and string-length(.) &lt; 100
			and ($lfz/@font-style='bold'  or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))
			">
	  <xsl:text>h4</xsl:text>
	</xsl:when>
	<xsl:when test="($maxfs*1.0)=($lfz/@font-size*1.0)
			and ($lfz/@font-style='bold'  or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))
                        and string-length(.) &lt; 100
                        and not(matches(.,'^[0-9]+$'))
			">
	  <xsl:text>h1</xsl:text>
	</xsl:when>
	<xsl:when test="($smaxfs*1.0)=($lfz/@font-size*1.0)
			and ($lfz/@font-style='bold'  or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))
                        and string-length(.) &lt; 100
                        and not(matches(.,'^[0-9]+$'))
			">
	  <xsl:text>h2</xsl:text>
	</xsl:when>
	<xsl:when test="($tmaxfs*1.0)=($lfz/@font-size*1.0)
			and ($lfz/@font-style='bold'  or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))
                        and string-length(.) &lt; 100
                        and not(matches(.,'^[0-9]+$'))
			">
	  <xsl:text>h3</xsl:text>
	</xsl:when>
	<xsl:when test="($fmaxfs*1.0)=($lfz/@font-size*1.0)
			and ($lfz/@font-style='bold'  or $lfz/@family-style='bold' or not(matches(.,'[a-z]')))
                        and string-length(.) &lt; 100
                        and not(matches(.,'^[0-9]+$'))
			">
	  <xsl:text>h4</xsl:text>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:text>div</xsl:text>
	</xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <xsl:element name="{$ename}">
      <xsl:if test="not($ename='xxx')">
	<xsl:attribute name="maxfs" select="$maxfs"/>
	<xsl:attribute name="smaxfs" select="$smaxfs"/>
	<xsl:attribute name="tmaxfs" select="$tmaxfs"/>
	<xsl:attribute name="fmaxfs" select="$fmaxfs"/>
	<xsl:attribute name="data-alto-name" select="'TextBlock'"/>
	<xsl:if test="$lfz">
	  <xsl:attribute name="font-size">
	    <xsl:value-of select="$lfz/@font-size"/>
	  </xsl:attribute>
	</xsl:if>
	<xsl:if test="@class">
	  <xsl:attribute name="class">
	    <xsl:value-of select="@class"/>
	  </xsl:attribute>
	</xsl:if>
      </xsl:if>
      <xsl:apply-templates />
    </xsl:element>
  </xsl:template>
</xsl:stylesheet>
