<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fn="http://www.w3.org/2005/xpath-functions"
		xmlns:scb="http://www.xsweet.org/2022/scb-data"
		xmlns:fnc="http://www.xsweet.org/2022/ext"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" />
  <xsl:include href="scb-data.xsl" />
  <xsl:template match="div[(@data-alto-name='TextBlock' or @data-alto-name='tr')
                       and string-length(.) &lt; 150]" priority="100">
    <xsl:param name="lfz" select="descendant::span[@font-style or @family-style][1]" />
    <xsl:param name="maxfs" select="max(//span[@font-size]/@font-size)" />
    <xsl:param name="smaxfs" select="max(//span[(@font-size*1.0) &lt; ($maxfs*1.0)]/@font-size)" />
    <xsl:param name="tmaxfs" select="max(//span[(@font-size*1.0) &lt; ($smaxfs*1.0)]/@font-size)" />
    <xsl:param name="fmaxfs" select="max(//span[(@font-size*1.0) &lt; ($tmaxfs*1.0)]/@font-size)" />
    <xsl:param name="fcnt" select="count(following-sibling::div)" />
    <xsl:param name="tl" select="$scb-data//document/head/title" />
    <xsl:param name="au" select="$scb-data//document/head/authors" />
    <xsl:param name="aff" select="$scb-data//document/head/affiliation" />
    <xsl:param name="ename">
      <xsl:choose>
	<xsl:when test="$tl/item [matches(fnc:getAlpha(current()), concat('^.{0,20}', fnc:getAlpha(.)))
			or matches(fnc:getAlpha(concat(current(), current()/following-sibling::*[1])), concat('^.{0,20}', fnc:getAlpha(.)))
			or matches(fnc:getAlpha(concat(current(), current()/following-sibling::*[1], current()/following-sibling::*[2])), concat('^.{0,20}', fnc:getAlpha(.)))
			]">
	  <xsl:text>title</xsl:text>
	</xsl:when>
	<xsl:when test="$au/item [matches(fnc:getAlpha(current()), concat('^.{0,20}', fnc:getAlpha(.)))
			or matches(fnc:getAlpha(concat(current(), current()/following-sibling::*[1])), concat('^.{0,20}', fnc:getAlpha(.)))
			or matches(fnc:getAlpha(concat(current(), current()/following-sibling::*[1], current()/following-sibling::*[2])), concat('^.{0,20}', fnc:getAlpha(.)))
			]">
	  <xsl:text>authors</xsl:text>
	</xsl:when>
	<xsl:when test="$aff/item [matches(fnc:getAlpha(current()), concat('^.{0,20}', fnc:getAlpha(.)))
			or matches(fnc:getAlpha(concat(current(), current()/following-sibling::*[1])), concat('^.{0,20}', fnc:getAlpha(.)))
			or matches(fnc:getAlpha(concat(current(), current()/following-sibling::*[1], current()/following-sibling::*[2])), concat('^.{0,20}', fnc:getAlpha(.)))
			]">
	  <xsl:text>affiliation</xsl:text>
	</xsl:when>
	<xsl:when test="matches(.,'^\s*([0-9][0-9.]+ +)?(Abstract|Summary|Introduction|Materials?|Methods?|Materials and methods|Results?|Discussions?|Conclusions?|Acknowledge?ments?|References?)\s*$')">
	  <xsl:text>h2</xsl:text>
	</xsl:when>
	<xsl:when test="matches(.,'^\s*[0-9]+[.]?\s.{3,}')
                        and string-length(.) &lt; 100
			and not(matches(.,'^[0-9 ]+$'))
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
    <xsl:param name="tag-name">
      <xsl:choose>
	<xsl:when test="$ename='title'">
	  <xsl:text>h1</xsl:text>
	</xsl:when>
	<xsl:when test="matches($ename,'^(authors|affiliation)$')">
	  <xsl:text>h3</xsl:text>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:value-of select="$ename"/>
	</xsl:otherwise>	
      </xsl:choose>
    </xsl:param>
    <xsl:if test="count(preceding::div[@data-alto-name='TextBlock'
                  and string-length(.) &lt; 100]) = 0">
      <table class="scb-data">
	<tr>
	  <td><h3>Title:</h3></td>
	  <td>
	    <h3>
	      <scb:title><xsl:value-of select="$scb-data//document/head/title"/></scb:title>
	    </h3>
	  </td>
	</tr>
	<tr>
	  <td><h3>Authors:</h3></td>
	  <td>
	    <h3 class="authors">
	      <xsl:copy-of select="$scb-data//document/head/authors"/>
	    </h3>
	  </td>
	</tr>
	<tr>
	  <td><h3>Affiliations:</h3></td>
	  <td>
	    <h3 class="affiliation">
	      <xsl:copy-of select="$scb-data//document/head/affiliation"/>
	    </h3>
	  </td>
	</tr>
      </table>
    </xsl:if>
    <xsl:element name="{$tag-name}">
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
	<xsl:attribute name="class">
	  <xsl:value-of select="$ename"/>
	</xsl:attribute>
	<xsl:if test="$lfz/@font-family">
	  <xsl:attribute name="font-family">
	    <xsl:value-of select="$lfz/@font-family"/>
	  </xsl:attribute>
	</xsl:if>
	<xsl:if test="@line-height">
	  <xsl:attribute name="line-height">
	    <xsl:value-of select="@line-height"/>
	  </xsl:attribute>
	</xsl:if>
      </xsl:if>
      <xsl:apply-templates />
    </xsl:element>
  </xsl:template>
  <xsl:template match="div[@data-alto-name='Page']/div[1]">
    <xsl:param name="hd" select="replace(replace(.,'[0-9]+$',''),'^[0-9]+','')"/>
    <xsl:choose>
      <xsl:when test="matches(following-sibling::*[1],'^([a-z]|[0-9]+[. ])')
                      or ../following-sibling::*/div[1][replace(replace(.,'[0-9]+$',''),'^[0-9]+','')=$hd]">
	<div data-alto-name="header">
	  <xsl:apply-templates />
	</div>
      </xsl:when>
      <xsl:otherwise>
	<xsl:copy>
	  <xsl:apply-templates />
	</xsl:copy>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="div[(count(preceding-sibling::*) = 0
                       or count(following-sibling::*) = 0)
		       and matches(.,'^([0-9 \s\t]{10,}|[0-9]+)$')]" priority="1000"/>
  <xsl:function name="fnc:getAlpha">
    <xsl:param name="tag" />
    <xsl:value-of select="replace($tag,'[^A-Za-z0-9]+','')" />
  </xsl:function>
</xsl:stylesheet>
