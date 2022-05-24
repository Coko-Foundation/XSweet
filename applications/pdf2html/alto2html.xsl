<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:param name="pagestyle" select="'border: solid thin black; margin: 2em;'"/>
  <xsl:param name="superstyle" select="'vertical-align:baseline; position:relative; top:-0.4em;'"/>
  <xsl:param name="substyle" select="'vertical-align:baseline; position:relative; top:0.4em;'"/>
  <xsl:output method="xhtml" />
  <xsl:template match="/">
    <html>
      <head>
	<xsl:apply-templates select="//alto:Styles"/>
      </head>
      <body>
	<xsl:apply-templates select="//alto:Page"/>
      </body>
    </html>
  </xsl:template>
  <xsl:template match="alto:Styles">
    <style>
      [data-alto-name=Page] {
      <xsl:value-of select="$pagestyle" />
      }
      td {
      border: thin solid black;	   
      }
      <xsl:apply-templates />
    </style>
  </xsl:template>
  <xsl:template match="alto:Page">
    <!--TODO: Page-breaks yet to be handled-->
    <div data-alto-name="{local-name(.)}">
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
    </div>
  </xsl:template>
  <xsl:template match="alto:TextBlock[count(alto:TextLine[count(alto:SP) &lt; 2]) &gt; 2]" priority="10">
    <tr>
      <xsl:attribute name="class">
	<xsl:value-of select="local-name(.)"/>
      </xsl:attribute>
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
    </tr>
  </xsl:template>
  <xsl:template match="alto:TextBlock">
    <span data-alto-name="{local-name(.)}">
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
      <!--Handling line-breaks here-->
      <xsl:if test="*[not(position()=last())] or *[not(matches(.,'(\-|­|[.])$'))]">
	<xsl:text>&#x20;</xsl:text>
      </xsl:if>
    </span>
  </xsl:template>
  <xsl:template match="alto:TextBlock[count(alto:TextLine) = 1]">
    <xsl:param name="tag">
      <xsl:choose>
	<xsl:when test="count(alto:TextLine[1]/alto:SP[@WIDTH &gt; 0.1]) &lt; 6
                        and matches(alto:TextLine[1]/alto:String[1]/@CONTENT,'^[^a-z]')">
	  <xsl:text>div</xsl:text>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:text>span</xsl:text>
	</xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <xsl:element name="{$tag}">
      <xsl:attribute name="data-alto-name">
	<xsl:value-of select="local-name(.)"/>
      </xsl:attribute>
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
    </xsl:element>
    <xsl:if test="count(preceding-sibling::alto:TextBlock[1]/alto:TextLine) = 1 
                  and count(preceding-sibling::alto:TextBlock[1]/alto:TextLine[1]/alto:SP[@WIDTH &gt; 0.1])-count(alto:TextLine[1]/alto:SP[@WIDTH &gt; 0.1]) &gt; 6
                  and matches(alto:TextLine[1]/alto:String[1]/@CONTENT,'^[a-z]')">
      <br />
    </xsl:if>
  </xsl:template>
  <xsl:template match="alto:TextBlock[count(alto:TextLine) &gt; 1]">
    <div data-alto-name="{local-name(.)}">
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
    </div>
  </xsl:template>
  <xsl:template match="alto:TextStyle">
    .<xsl:value-of select="@ID"/> {
    <xsl:if test="@FONTTYPE">
      font-family: <xsl:apply-templates select="@FONTTYPE"/>;
    </xsl:if>
    <xsl:if test="@FONTSIZE">
      font-size: <xsl:apply-templates select="@FONTSIZE"/>;
    </xsl:if>
    <xsl:if test="@FONTSTYLE='italics' or @FONTSTYLE='bold italics'">
      font-style: italic;
    </xsl:if>
    <xsl:if test="@FONTSTYLE='bold' or @FONTSTYLE='bold italics'">
      font-weight: bold;
    </xsl:if>
    <xsl:if test="@FONTSTYLE='superscript'">
      <xsl:value-of select="$superstyle"/>
    </xsl:if>
    <xsl:if test="@FONTSTYLE='subscript'">
      <xsl:value-of select="$substyle"/>
    </xsl:if>
    }
  </xsl:template>
  <xsl:template match="alto:TextLine[count(../alto:TextLine[count(alto:SP) &lt; 2]) &gt; 2]"  priority="10">
    <td>
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
    </td>
  </xsl:template>
  <xsl:template match="alto:TextLine">
    <span data-alto-name="{local-name(.)}">
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
      <!--Handling line-breaks here-->
      <xsl:if test="*[not(position()=last())] or *[not(matches(.,'(\-|­)$'))]">
	<xsl:text>&#x20;</xsl:text>
      </xsl:if>
    </span>
  </xsl:template>
  <xsl:template match="alto:String">
    <xsl:param name="styleId" select="@STYLEREFS" />
    <xsl:param name="styletag" select="//alto:TextStyle[@ID=$styleId]"/>
    <xsl:param name="style" select="$styletag/@FONTSTYLE" />
    <span data-alto-name="{local-name(.)}">
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:if test="$style">
	<xsl:attribute name="font-style">
	  <xsl:value-of select="$style"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:value-of select="@CONTENT"/>
    </span>
  </xsl:template>
  <xsl:template match="alto:SP[@WIDTH &gt; 0.1]">
    <span data-alto-name="{local-name(.)}">
      <xsl:if test="preceding-sibling::alto:String[1]/@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="preceding-sibling::alto:String[1]/@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:text>&#x20;</xsl:text>
    </span>
  </xsl:template>
</xsl:stylesheet>
