<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:exsl="http://exslt.org/common" xmlns:thr='http://purl.org/syndication/thread/1.0' xmlns:georss='http://www.georss.org/georss' xmlns:gd='http://schemas.google.com/g/2005' extension-element-prefixes="exsl" exclude-result-prefixes="thr georss gd" version="1.0">

    <xsl:import href="transform-blogger-atom-export-common.xsl"></xsl:import>

    <xsl:output method="html" encoding="UTF-8" />

    <xsl:variable name="siteRootUrl">https://www.supertitle.org/content/dlog/app</xsl:variable>

    <!-- generates all posts, the index and the count -->
    <xsl:template match="/">
        <xsl:apply-templates select="/feed/entry[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid']" />
        <xsl:apply-templates select="/feed[entry/category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid'][position() &lt; 5]" mode="index" />
        <exsl:document href="./result.html">
            <html>
                <head>
                    <link rel="stylesheet" href="screen.css"></link>
                </head>
                <body>
                    <ul>
                        <li>
                            <p>entries: <xsl:value-of select="count(/feed/entry[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid'])"></xsl:value-of></p>
                        </li>
                    </ul>
                    <div id="footer">
                        <p>This page uses fonts from <a href="https://github.com/theleagueof/fanwood">The League of Movable Type</a>.</p>
                    </div>
                </body>
            </html>
        </exsl:document>
    </xsl:template>

    <!-- generates an index of all posts -->
    <xsl:template match="/feed" mode="index">
        <exsl:document href="./postIndex.html">
            <xsl:text disable-output-escaping='yes'>&lt;!DOCTYPE html&gt;</xsl:text>
            <html>
                <head>
                    <meta charset="utf-8" />
                    <link rel="stylesheet" href="../../../palette.css"></link>
                    <link rel="stylesheet" href="../../../screen.css"></link>
                    <link rel="stylesheet" href="screen.css"></link>
                </head>
                <body>
                    <div class="navigation">
                        <a id="navigatehome" href="../../../index.html">Supertitle Home</a>
                    </div>
                    <xsl:apply-templates select="entry[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid'][generate-id(.)=generate-id(key('postYearKey', substring(published, 1, 4))[1])]" mode="index"></xsl:apply-templates>
                    <script src="../../../app.js" type="module"></script>
                    <div id="footer">
                        <p>This page uses fonts from <a href="https://github.com/theleagueof/fanwood">The League of Movable Type</a>.</p>
                    </div>
                </body>
            </html>
        </exsl:document>
    </xsl:template>

    <!-- in the index, lists the posts for a single year -->
    <xsl:template match="entry[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid']" mode="index">
        <h1 class="postYear"><xsl:value-of select="substring(published, 1, 4)"></xsl:value-of></h1>
        <ul>
            <xsl:for-each select="key('postYearKey', substring(published, 1, 4))">
                <li>
                    <p>
                        <a>
                            <xsl:attribute name="href">
                                <xsl:apply-templates select="." mode="linkref">
                                    <xsl:with-param name="linkSource">index</xsl:with-param>
                                </xsl:apply-templates>
                            </xsl:attribute>
                            <xsl:apply-templates select="." mode="title" />
                        </a>
                    </p>
                </li>
            </xsl:for-each>
        </ul>
    </xsl:template>

    <!-- prints a paragraph, followed by a pull quote if appropriate -->
    <xsl:template match="p">
        <xsl:variable name="pullQuoteGapCharacterCount">2400</xsl:variable>
        <xsl:variable name="countAllPreviousParagraphs">
            <xsl:value-of select="text()" />
            <xsl:for-each select="preceding-sibling::p">
                <xsl:value-of select="text()" />
            </xsl:for-each>
        </xsl:variable>
        <xsl:variable name="countAllPreviousParagraphsButOne">
            <xsl:for-each select="preceding-sibling::p">
                <xsl:value-of select="text()" />
            </xsl:for-each>
        </xsl:variable>
        <p>
            <xsl:apply-templates></xsl:apply-templates>
            <!--
            <xsl:text> </xsl:text>
            <xsl:value-of select="string-length($countAllPreviousParagraphsButOne)" /> ;
            <xsl:value-of select="string-length($countAllPreviousParagraphs)" />
            -->
        </p>
        <xsl:if test="string-length($countAllPreviousParagraphs) &gt; $pullQuoteGapCharacterCount * 1 and string-length($countAllPreviousParagraphsButOne) &lt; $pullQuoteGapCharacterCount * 1">
            <xsl:call-template name="pullQuote">
                <xsl:with-param name="pullQuoteIndex" as="float" select="1" />
            </xsl:call-template>
        </xsl:if>
        <xsl:if test="string-length($countAllPreviousParagraphs) &gt; $pullQuoteGapCharacterCount * 2 and string-length($countAllPreviousParagraphsButOne) &lt; $pullQuoteGapCharacterCount * 2">
            <xsl:call-template name="pullQuote">
                <xsl:with-param name="pullQuoteIndex" as="float" select="2" />
            </xsl:call-template>
        </xsl:if>
        <xsl:if test="string-length($countAllPreviousParagraphs) &gt; $pullQuoteGapCharacterCount * 3 and string-length($countAllPreviousParagraphsButOne) &lt; $pullQuoteGapCharacterCount * 3">
            <xsl:call-template name="pullQuote">
                <xsl:with-param name="pullQuoteIndex" as="float" select="3" />
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="pullQuote">
        <xsl:param name="pullQuoteIndex" select="1" />
        <xsl:if test="count(../p[mark/@class='pullQuote'][$pullQuoteIndex]) &gt; 0">
            <div class="pullQuote">
                <xsl:value-of select="../p[mark/@class='pullQuote'][$pullQuoteIndex]/mark" />
            </div>
        </xsl:if>
    </xsl:template>
</xsl:stylesheet>
