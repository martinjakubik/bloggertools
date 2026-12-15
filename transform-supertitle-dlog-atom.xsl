<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:exsl="http://exslt.org/common" xmlns:thr='http://purl.org/syndication/thread/1.0' xmlns:georss='http://www.georss.org/georss' xmlns:gd='http://schemas.google.com/g/2005' extension-element-prefixes="exsl" exclude-result-prefixes="thr georss gd" version="1.0">

    <xsl:import href="transform-blogger-atom-export-common.xsl"></xsl:import>

    <xsl:output method="html" encoding="UTF-8" />

    <xsl:variable name="siteRootUrl">https://www.supertitle.org/content/dlog/app</xsl:variable>

    <xsl:param name="numberOfPostsInIndex">10</xsl:param>

    <xsl:param name="tag">magazine</xsl:param>

    <!-- generates all posts, the index and the count -->
    <xsl:template match="/">
        <xsl:apply-templates select="/feed/entry[category/@term='post'][id!='uuid']" />
        <xsl:apply-templates select="/feed" mode="index" />
        <xsl:call-template name="count-posts" select="."></xsl:call-template>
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
                    <div id="indexPage">
                        <div class="navigation">
                            <a id="navigatehome" href="../../../index.html">Supertitle Home</a>
                        </div>
                        <xsl:apply-templates select="entry[category/@term='post'][@tag=$tag][id!='uuid']" mode="index"></xsl:apply-templates>
                    </div>
                    <script src="../../../app.js" type="module"></script>
                    <div id="footer">
                        <p>This page uses fonts from <a href="https://github.com/theleagueof/fanwood">The League of Movable Type</a>.</p>
                    </div>
                </body>
            </html>
        </exsl:document>
    </xsl:template>

    <!-- in the index, skips all posts by default -->
    <xsl:template match="entry[category/@term='post']" mode="index">
    </xsl:template>

    <!-- in the index, adds the first n posts -->
    <xsl:template match="entry[category/@term='post'][id!='uuid']" mode="index">
        <xsl:choose>
            <!-- for the second post, generates title and preview, and adds an image -->
            <xsl:when test="@tag=$tag and position() = 2">
                <a class="indexPost">
                    <xsl:attribute name="href">
                        <xsl:apply-templates select="." mode="linkref">
                            <xsl:with-param name="linkSource">index</xsl:with-param>
                        </xsl:apply-templates>
                    </xsl:attribute>
                    <div>
                        <p class="title">
                            <span><xsl:apply-templates select="." mode="title" /></span>
                        </p>
                        <p>
                            <xsl:value-of select="substring(./content/div/p[position() &gt; 1], 0, 200)"></xsl:value-of>
                        </p>
                    </div>
                </a>
                <a class="indexPost">
                    <xsl:attribute name="href">
                        <xsl:apply-templates select="." mode="linkref">
                            <xsl:with-param name="linkSource">index</xsl:with-param>
                        </xsl:apply-templates>
                    </xsl:attribute>
                    <xsl:element name="img">
                        <xsl:attribute name="src">
                            <xsl:value-of select="./content/div/img[1]/@src" />
                        </xsl:attribute>
                    </xsl:element>
                </a>
            </xsl:when>
            <!-- for the fourth post, adds an image, then generates title and preview in following tile -->
            <xsl:when test="@tag=$tag and position() = 4">
                <a class="indexPost">
                    <xsl:attribute name="href">
                        <xsl:apply-templates select="." mode="linkref">
                            <xsl:with-param name="linkSource">index</xsl:with-param>
                        </xsl:apply-templates>
                    </xsl:attribute>
                    <xsl:element name="img">
                        <xsl:attribute name="src">
                            <xsl:value-of select="./content/div/img[1]/@src" />
                        </xsl:attribute>
                    </xsl:element>
                </a>
                <a class="indexPost">
                    <xsl:attribute name="href">
                        <xsl:apply-templates select="." mode="linkref">
                            <xsl:with-param name="linkSource">index</xsl:with-param>
                        </xsl:apply-templates>
                    </xsl:attribute>
                    <div>
                        <p class="title">
                            <span><xsl:apply-templates select="." mode="title" /></span>
                        </p>
                        <p>
                            <xsl:value-of select="substring(./content/div/p[position() &gt; 1], 0, 200)"></xsl:value-of>
                        </p>
                    </div>
                </a>
            </xsl:when>
            <!-- for all posts but the second and fourth, generates the title and preview text -->
            <xsl:when test="@tag=$tag and position() &lt;= $numberOfPostsInIndex">
                <a class="indexPost">
                    <xsl:attribute name="href">
                        <xsl:apply-templates select="." mode="linkref">
                            <xsl:with-param name="linkSource">index</xsl:with-param>
                        </xsl:apply-templates>
                    </xsl:attribute>
                    <div>
                        <p class="title">
                            <span><xsl:apply-templates select="." mode="title" /></span>
                        </p>
                        <p>
                            <xsl:value-of select="substring(./content/div/p[position() &gt; 1], 0, 200)"></xsl:value-of>
                        </p>
                    </div>
                </a>
            </xsl:when>
            <xsl:otherwise>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <!-- generates a single post -->
    <xsl:template match="entry[category/@term='post'][id!='uuid']">
        <xsl:variable name="postId" select="id"></xsl:variable>
        <xsl:variable name="postYear" select="substring(published, 1, 4)"></xsl:variable>
        <xsl:variable name="postMonth" select="substring(published, 6, 2)"></xsl:variable>
        <xsl:variable name="postFilename">
            <xsl:apply-templates select="." mode="filename" />
        </xsl:variable>
        <xsl:if test="@tag=$tag">
            <exsl:document href="./{$postYear}/{$postMonth}/{$postFilename}.html">
                <xsl:text disable-output-escaping='yes'>&lt;!DOCTYPE html&gt;</xsl:text>
                <html>
                    <head>
                        <meta charset="utf-8" />
                        <link rel="stylesheet" type="text/css" media="screen">
                            <xsl:attribute name="href">
                                <xsl:text>../../../../../palette.css</xsl:text>
                            </xsl:attribute>
                        </link>
                        <link rel="stylesheet" type="text/css" media="screen">
                            <xsl:attribute name="href">
                                <xsl:text>../../../../../screen.css</xsl:text>
                            </xsl:attribute>
                        </link>
                        <link rel="stylesheet" type="text/css" media="screen">
                            <xsl:attribute name="href">
                                <xsl:text>../../screen.css</xsl:text>
                            </xsl:attribute>
                        </link>
                    </head>
                    <body>
                        <div class="post">
                            <div class="navigation">
                                <xsl:if test="./following-sibling::*[category/@term='post'][id!='uuid'][@tag=$tag][1]">
                                    <a>
                                        <xsl:attribute name="href">
                                            <xsl:apply-templates select="./following-sibling::*[category/@term='post'][@tag=$tag][1]" mode="linkref">
                                                <xsl:with-param name="linkSource">post</xsl:with-param>
                                            </xsl:apply-templates>
                                        </xsl:attribute>
                                        <xsl:text>previous</xsl:text>
                                    </a>
                                </xsl:if>
                                <a href="../../postIndex.html">up</a>
                                <xsl:if test="./preceding-sibling::*[category/@term='post'][id!='uuid'][@tag=$tag][1]">
                                    <xsl:if test="./preceding-sibling::*[category/@term='post'][@tag=$tag][1]/id != 'uuid'">
                                        <a>
                                            <xsl:attribute name="href">
                                                <xsl:apply-templates select="./preceding-sibling::*[category/@term='post'][@tag=$tag][1]" mode="linkref">
                                                    <xsl:with-param name="linkSource">post</xsl:with-param>
                                                </xsl:apply-templates>
                                            </xsl:attribute>
                                            <xsl:text>next</xsl:text>
                                        </a>
                                    </xsl:if>
                                </xsl:if>
                            </div>
                            <div class="postTitle">
                                <span><xsl:apply-templates select="." mode="title" /></span>
                            </div>
                            <div class="metadata">
                                <div class="postDatePublished"><xsl:value-of select="published" /></div>
                                <div class="postDateUpdated"><xsl:value-of select="updated" /></div>
                                <div class="postId"><xsl:value-of select="id" /></div>
                            </div>
                            <div class="postContent">
                                <xsl:apply-templates select="content" />
                            </div>
                            <div class="comments">
                                <xsl:for-each select="/feed/entry[thr:in-reply-to/@ref=$postId]">
                                    <div class="comment">
                                        <div class="commentTitle"><xsl:value-of select="title" /></div>
                                        <div class="metadata">
                                            <div class="commentDatePublished"><xsl:value-of select="published" /></div>
                                            <div class="commentDateUpdated"><xsl:value-of select="updated" /></div>
                                            <div class="commentId"><xsl:value-of select="id" /></div>
                                        </div>
                                        <div class="commentContent"><xsl:value-of select="content" /></div>
                                    </div>
                                </xsl:for-each>
                            </div>
                        </div>
                        <div id="footer">
                            <p>This page uses <a href="https://github.com/theleagueof/raleway">fonts</a> <a href="https://github.com/theleagueof/fanwood">from</a> <a href="https://www.theleagueofmoveabletype.com">The League of Movable Type</a>.</p>
                        </div>
                    </body>
                </html>
            </exsl:document>
        </xsl:if>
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
