<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xlink="http://www.w3.org/1999/xlink"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:functx="http://www.functx.com"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" indent="yes"/>
  <xsl:preserve-space elements="*" />
  <xsl:template match="/">
    <html>
      <head>
	<meta charset="utf-8"/>
	<title><xsl:value-of select="//front/article-meta/title-group"/></title>
	<style>
	  div.authors { margin-bottom: 0.5em; }
	  div.affiliation { font-style: italic; }
	</style>
      </head>
      <body>
	<xsl:apply-templates/>
      </body>
    </html>
  </xsl:template>
  
  <xsl:template match="article-meta/title-group">
    <h1>
      <xsl:apply-templates/>
    </h1>
  </xsl:template>
  
  <xsl:template match="article-meta/contrib-group">
    <div class="authors">
      <xsl:apply-templates/>
    </div>
  </xsl:template>

  <xsl:template match="contrib-group/contrib/name/given-names">
    <xsl:text> </xsl:text>
    <xsl:apply-templates/>
  </xsl:template> 
  
  <xsl:template match="article-meta/contrib-group/contrib">
    <xsl:if test="position() &gt; 1">
      <xsl:text>, </xsl:text>
    </xsl:if>
    <xsl:apply-templates/>
  </xsl:template>
  
  <xsl:template match="article-meta/aff">
    <div class="affiliation">
      <xsl:apply-templates/>
    </div>
  </xsl:template>
  
  <xsl:template match="article-meta/aff/city">
    <xsl:text>, </xsl:text>
    <xsl:apply-templates/>
  </xsl:template>
  
  <xsl:template match="article-meta/aff/country">
    <xsl:text>, </xsl:text>
    <xsl:apply-templates/>
  </xsl:template>
  
  <xsl:template match="article-meta/abstract">
    <h2>Abstract</h2>
    <div class="abstract">
      <xsl:apply-templates/>
    </div>
  </xsl:template>
  <xsl:template match="body/sec/title">
    <h2>
      <xsl:apply-templates/>
    </h2>
  </xsl:template>
  <xsl:template match="body/sec/sec/title">
    <h3>
      <xsl:apply-templates/>
    </h3>
  </xsl:template>
  <xsl:template match="body/sec/sec/sec/title">
    <h4>
      <xsl:apply-templates/>
    </h4>
  </xsl:template>

  <xsl:template match="title">
    <h4>
      <xsl:apply-templates/>
    </h4>
  </xsl:template>

  <xsl:template match="xref[@ref-type='aff']">
    <!--<sup><a href="#{@rid}"></a></sup>-->
    <xsl:apply-templates/>
  </xsl:template>

  <xsl:template match="xref[@ref-type='bibr']">
    <a href="#{@rid}"><xsl:apply-templates/></a>
  </xsl:template>

  <xsl:template match="ref-list">
    <h2>References</h2>
    <ol>
      <xsl:apply-templates/>
    </ol>
  </xsl:template>

  <xsl:template match="p">
    <p>
      <xsl:apply-templates/>
    </p>
  </xsl:template>

  <xsl:template match="ref">
    <li id="{@id}">
      <p>
	<xsl:apply-templates/>
      </p>
    </li>
  </xsl:template>

  <xsl:template match="element-citation">
    <xsl:apply-templates select="person-group"/>
    <xsl:apply-templates select="*[name() != 'person-group']"/>
  </xsl:template>
  
  <xsl:template match="element-citation/person-group/name">
    <xsl:choose>
      <xsl:when test="surname">
	<xsl:value-of select="node()"/><xsl:text></xsl:text>
	<xsl:value-of select="name/given-names"/><xsl:text>, </xsl:text>
      </xsl:when>
      <xsl:otherwise>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template> 
  
  <xsl:template match="element-citation/source">
    <xsl:text> </xsl:text>
    <i><xsl:apply-templates/></i>
  </xsl:template>

  <xsl:template match="element-citation/year|element-citation/issue">
    <xsl:text> (</xsl:text>
    <xsl:apply-templates/>
    <xsl:text>) </xsl:text>
  </xsl:template>

  <xsl:template match="element-citation/volume">
    <b><xsl:apply-templates/></b>
  </xsl:template>

  <xsl:template match="element-citation/volume">
    <b><xsl:apply-templates/></b>
  </xsl:template>

  <xsl:template match="element-citation/fpage">
    <xsl:text>, </xsl:text>
    <xsl:apply-templates/>
  </xsl:template>

  <xsl:template match="element-citation/lpage">
    <xsl:text>&#x2013;</xsl:text>
    <xsl:apply-templates/>
  </xsl:template>

</xsl:stylesheet>
