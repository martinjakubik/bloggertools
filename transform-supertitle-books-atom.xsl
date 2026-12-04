<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:exsl="http://exslt.org/common" xmlns:thr='http://purl.org/syndication/thread/1.0' xmlns:georss='http://www.georss.org/georss' xmlns:gd='http://schemas.google.com/g/2005' extension-element-prefixes="exsl" exclude-result-prefixes="thr georss gd" version="1.0">

    <xsl:import href="transform-blogger-atom-export-common.xsl"></xsl:import>

    <xsl:output method="html" encoding="UTF-8" />

    <xsl:variable name="siteRootUrl">https://www.supertitle.org/content/books/app</xsl:variable>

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

    <!-- generates a single post -->
    <xsl:template match="entry[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid']">
        <xsl:variable name="postId" select="id"></xsl:variable>
        <xsl:variable name="postYear" select="substring(published, 1, 4)"></xsl:variable>
        <xsl:variable name="postMonth" select="substring(published, 6, 2)"></xsl:variable>
        <xsl:variable name="postFilename">
            <xsl:apply-templates select="." mode="filename" />
        </xsl:variable>
        <exsl:document href="./{$postYear}/{$postMonth}/{$postFilename}.html">
            <xsl:text disable-output-escaping='yes'>&lt;!DOCTYPE html&gt;</xsl:text>
            <html>
                <head>
                    <meta charset="utf-8" />
                    <link rel="stylesheet" title="supertitle:books" type="text/css" media="screen">
                        <xsl:attribute name="href">
                            <xsl:text>../../../../../palette.css</xsl:text>
                        </xsl:attribute>
                    </link>
                    <link rel="stylesheet" title="supertitle:books" type="text/css" media="screen">
                        <xsl:attribute name="href">
                            <xsl:text>../../../../../screen.css</xsl:text>
                        </xsl:attribute>
                    </link>
                    <link rel="stylesheet" title="supertitle:books" type="text/css" media="screen">
                        <xsl:attribute name="href">
                            <xsl:text>../../screen.css</xsl:text>
                        </xsl:attribute>
                    </link>
                </head>
                <body>
                    <div class="navigation">
                        <xsl:if test="./following-sibling::*[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid'][1]">
                            <a>
                                <xsl:attribute name="href">
                                    <xsl:apply-templates select="./following-sibling::*[category/@term='http://schemas.google.com/blogger/2008/kind#post'][1]" mode="linkref">
                                        <xsl:with-param name="linkSource">post</xsl:with-param>
                                    </xsl:apply-templates>
                                </xsl:attribute>
                                <xsl:text>previous</xsl:text>
                            </a>
                        </xsl:if>
                        <a href="../../postIndex.html">up</a>
                        <xsl:if test="./preceding-sibling::*[category/@term='http://schemas.google.com/blogger/2008/kind#post'][id!='uuid'][1]">
                            <xsl:if test="./preceding-sibling::*[category/@term='http://schemas.google.com/blogger/2008/kind#post'][1]/id != 'uuid'">
                                <a>
                                    <xsl:attribute name="href">
                                        <xsl:apply-templates select="./preceding-sibling::*[category/@term='http://schemas.google.com/blogger/2008/kind#post'][1]" mode="linkref">
                                            <xsl:with-param name="linkSource">post</xsl:with-param>
                                        </xsl:apply-templates>
                                    </xsl:attribute>
                                    <xsl:text>next</xsl:text>
                                </a>
                            </xsl:if>
                        </xsl:if>
                    </div>
                    <div class="post">
                        <div class="postTitle">
                            <xsl:apply-templates select="." mode="title" />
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
    </xsl:template>

    <!-- prints a paragraph -->
    <xsl:template match="p">
        <p> <xsl:apply-templates></xsl:apply-templates> </p>
    </xsl:template>
</xsl:stylesheet>
