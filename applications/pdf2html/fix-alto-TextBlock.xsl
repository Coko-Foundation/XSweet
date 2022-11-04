<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fnc="http://www.xsweet.org/2022/ext"
		exclude-result-prefixes="#all">
  <xsl:output method="xml" indent="yes"/>
  <xsl:preserve-space elements="*"/>
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="alto:Page">
    <xsl:param name="pgW" select="@WIDTH" />
    <xsl:param name="tW" select="max(descendant::alto:TextLine/@WIDTH)" />
    <xsl:param name="htW" select="(($tW)*0.5)" />
    <xsl:param name="cTB" select="count(descendant::alto:TextLine)" />
    <xsl:param name="chTB" select="count(descendant::alto:TextLine[((@WIDTH) &lt; ($htW)) and ((@WIDTH) &gt; (($htW)*0.3))])" />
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
        <xsl:param name="lastwords" select="'^(the|is|in|of|for|was|from|to|and|that|where|as|can|could|may|also|be|.*[-,;]|In[:]?|.*:)$'" />
    <xsl:copy>
      <!--xsl:attribute name="mAvg" select="fnc:avg(alto:TextLine/@data-alto-above-space[(.) &gt; 0])" /-->
      <xsl:choose>
	<xsl:when test="($columns) &gt; 0">
	  <!--complicated beast of a code follows that need to be tamed or converted or let it grow wild into machine-learning-->
	  <!--three numbers in list to be checked for descending order-->
	  <xsl:for-each-group select="*" group-starting-with="*[(local-name(.) = 'TextBlock'
							           and not(fnc:most-frequent(alto:TextLine/alto:String/@STYLEREFS) = fnc:most-frequent(preceding-sibling::alto:TextBlock[1]/alto:TextLine/alto:String/@STYLEREFS)))
                                                              or (local-name(.) = 'TextBlock'
							          and (count(alto:TextLine) = 1 and count(alto:TextLine[1]/alto:String) &lt; 6)
								  and count(preceding-sibling::*[1]/alto:TextLine[1]/alto:String) &lt; 6)
							      or (local-name(.) = 'TextLine'
							           and local-name(preceding-sibling::*[1])='TextBlock')
							      or (count(alto:TextLine) &gt; 1 and count(alto:TextLine) &lt; 4)
							      or count(alto:TextLine[number(@data-alto-above-space) &lt; 0]) &gt; 0
							      or (local-name(.) = 'TextLine' and local-name(preceding-sibling::*[1]) = 'TextLine'
							           and (number(preceding-sibling::*[1]/@WIDTH)+number(preceding-sibling::*[1]/@HPOS) &lt; 100)
								   and not(number(@HPOS) &gt; number(preceding-sibling::*[1]/@HPOS)+number(preceding-sibling::*[1]/@WIDTH)))
							      or (number(@data-alto-above-space) &gt; -0.0001
							           and local-name(.) = 'TextLine'
							           and not(matches(alto:String[1]/@CONTENT,'^[a-z][a-z]'))
								   and not(matches(preceding-sibling::*[1]/alto:String[last()]/@CONTENT,$lastwords))                                                                   and not(preceding-sibling::*[1]/*[last()][self::alto:SP])
								   and not(number(@HPOS) &gt; number(preceding-sibling::*[1]/@HPOS)+number(preceding-sibling::*[1]/@WIDTH))
								   and (
							      (number(preceding-sibling::alto:TextLine[1]/@data-alto-above-space) &gt; 0
							      and number(@data-alto-above-space) &gt; number(preceding-sibling::alto:TextLine[1]/@data-alto-above-space)+3)
							      or (matches(alto:String[1]/@CONTENT,'^(\[)?[0-9][.]?(\])?$')
							           and matches(preceding-sibling::alto:TextLine[1]/alto:String[1]/@CONTENT,'^(\[)?[0-9][.]?(\])?$')
							           and matches(following-sibling::alto:TextLine[1]/alto:String[1]/@CONTENT,'^(\[)?[0-9][.]?(\])?$'))
							      or //alto:TextStyle[@ID=current()/alto:String[1]/@STYLEREFS]/@FONTSTYLE='superscript'
							      or not(fnc:most-frequent(alto:String/@STYLEREFS) = fnc:most-frequent(preceding-sibling::alto:TextLine[1]/alto:String/@STYLEREFS))
							         and not(matches(//alto:TextStyle[@ID=fnc:most-frequent(current()/alto:String[1]/@STYLEREFS)][1]/@FONTSTYLE,'^(bold|italic)'))
	  						      or (count(../alto:TextLine/@data-alto-above-space[number(.) &gt; 0]) &gt; 2
							          and number(@data-alto-above-space) &gt; fnc:avg(../alto:TextLine/@data-alto-above-space[number(.) &gt; 0])+5)
							      or (number(@HPOS) &lt; number(preceding-sibling::alto:TextLine[1]/@HPOS)-5
							           and number(@HPOS) &lt; number(following-sibling::alto:TextLine[1]/@HPOS)-5)
							      or (number(@HPOS) &gt; number(preceding-sibling::alto:TextLine[1]/@HPOS)+5
							           and number(@HPOS) &gt; number(following-sibling::alto:TextLine[1]/@HPOS)+5
							           and number(@HPOS) &gt; number(following-sibling::alto:TextLine[2]/@HPOS)+5)
							      ))]">
	    <!-- and (@WIDTH) &gt; (preceding-sibling::alto:TextLine[1]/@WIDTH)-1
		 or (((@HPOS) &lt; (preceding-sibling::*[1]/@HPOS)-1
		 or (@HPOS) &lt; (following-sibling::*[1]/@HPOS)-1)
		 and (@HPOS) &lt; min(following-sibling::*[position() &lt; 4]/@HPOS))-->
	    <TextBlock HPOS="{current-group()[1]/@HPOS}" WIDTH="{current-group()[1]/@WIDTH}">
	      <xsl:choose>
		<xsl:when test="local-name(current-group()[1])='TextBlock'">
		  <xsl:for-each select="current-group()">
		    <xsl:choose>
		      <xsl:when test="local-name(.)='TextBlock'">
			<xsl:apply-templates />
		      </xsl:when>
		      <xsl:otherwise>
			<xsl:copy>
			  <xsl:copy-of select="@*"/>
			  <xsl:apply-templates/>
			</xsl:copy>
		      </xsl:otherwise>
		    </xsl:choose>
		  </xsl:for-each>
		</xsl:when>
		<xsl:otherwise>
		  <xsl:apply-templates select="current-group()"/>
		</xsl:otherwise>
	      </xsl:choose>
	    </TextBlock>
	  </xsl:for-each-group>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:apply-templates />
	</xsl:otherwise>
      </xsl:choose>
    </xsl:copy>
  </xsl:template>
  
  <xsl:template match="alto:TextLine">
    <xsl:copy>
      <xsl:copy-of select="@*" />
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>

  <xsl:function name="fnc:avg">
    <xsl:param name="el"/>
    <xsl:choose>
      <xsl:when test="not($el)">
	<xsl:text>0</xsl:text>
      </xsl:when>
      <xsl:when test="count($el) &gt; 0">
	<xsl:value-of select="sum($el) div count($el)"/>
      </xsl:when>
      <xsl:otherwise>
	<xsl:text>1000000000</xsl:text>
      </xsl:otherwise>
    </xsl:choose>	
  </xsl:function>
  
  <xsl:function name="fnc:most-frequent">
    <xsl:param name="tag"/>
    <xsl:choose>
      <xsl:when test="$tag">
	<xsl:variable name="items">
	  <items>
	    <xsl:for-each select="distinct-values($tag)">
	      <xsl:variable name="this" select="."/>
	      <item count="{count($tag[.=$this])}">
		<xsl:value-of select="."/>
	      </item>
	    </xsl:for-each>
	  </items>
	</xsl:variable>
	<xsl:variable name="max" select="max($items//alto:item/@count)"/>
	<xsl:value-of select="$items//alto:item[@count=$max][1]" />
      </xsl:when>
      <xsl:otherwise>
	<xsl:text>???</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>
</xsl:stylesheet>
