component output="false" {

  property name="dsn";

  public any function init(required struct config) {
    if (!structKeyExists(arguments.config, "dsn") || !len(trim(arguments.config.dsn))) {
      throw(type = "ConfigurationError", message = "Datasource is not configured for articles.");
    }

    variables.dsn = trim(arguments.config.dsn);
    return this;
  }

  public query function listPublished() {
    return queryExecute(
      "
        SELECT
          ArticleID,
          Slug,
          Title,
          SeoTitle,
          MetaDescription,
          CanonicalUrl,
          Summary,
          CreatedAt,
          UpdatedAt,
          PublishedAt
        FROM dbo.Articles
        WHERE Status = :status
        ORDER BY PublishedAt DESC, CreatedAt DESC
      ",
      {
        status = { value = "published", cfsqltype = "cf_sql_nvarchar" }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getPublishedBySlug(required string slug) {
    return queryExecute(
      "
        SELECT TOP 1
          ArticleID,
          Slug,
          Title,
          SeoTitle,
          MetaDescription,
          CanonicalUrl,
          Summary,
          Body,
          CreatedAt,
          UpdatedAt,
          PublishedAt
        FROM dbo.Articles
        WHERE Status = :status
          AND Slug = :slug
      ",
      {
        status = { value = "published", cfsqltype = "cf_sql_nvarchar" },
        slug = { value = arguments.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 }
      },
      { datasource = variables.dsn }
    );
  }

  public query function listAdmin() {
    return queryExecute(
      "
        SELECT
          ArticleID,
          Slug,
          Title,
          Status,
          CreatedAt,
          UpdatedAt,
          PublishedAt
        FROM dbo.Articles
        ORDER BY UpdatedAt DESC, CreatedAt DESC
      ",
      {},
      { datasource = variables.dsn }
    );
  }

  public query function getById(required numeric articleId) {
    return queryExecute(
      "
        SELECT TOP 1
          ArticleID,
          Slug,
          Title,
          SeoTitle,
          MetaDescription,
          CanonicalUrl,
          Summary,
          Body,
          Status,
          CreatedAt,
          UpdatedAt,
          PublishedAt,
          CreatedBy,
          UpdatedBy
        FROM dbo.Articles
        WHERE ArticleID = :articleId
      ",
      {
        articleId = { value = arguments.articleId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );
  }

  public boolean function slugExists(required string slug, numeric exceptArticleId = 0) {
    var result = queryExecute(
      "
        SELECT TOP 1 ArticleID
        FROM dbo.Articles
        WHERE Slug = :slug
          AND ArticleID <> :exceptArticleId
      ",
      {
        slug = { value = arguments.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
        exceptArticleId = { value = arguments.exceptArticleId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );

    return result.recordCount GT 0;
  }

  public numeric function saveAdminArticle(required struct article) {
    var articleId = val(arguments.article.articleId ?: 0);
    var publishedAtSql = "
      CASE
        WHEN :status = 'published' AND PublishedAt IS NULL THEN SYSUTCDATETIME()
        ELSE PublishedAt
      END
    ";
    var params = {
      slug = { value = arguments.article.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
      title = { value = arguments.article.title, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
      seoTitle = { value = arguments.article.seoTitle, cfsqltype = "cf_sql_nvarchar", maxlength = 255, null = !len(arguments.article.seoTitle) },
      metaDescription = { value = arguments.article.metaDescription, cfsqltype = "cf_sql_nvarchar", maxlength = 320, null = !len(arguments.article.metaDescription) },
      canonicalUrl = { value = arguments.article.canonicalUrl, cfsqltype = "cf_sql_nvarchar", maxlength = 500, null = !len(arguments.article.canonicalUrl) },
      summary = { value = arguments.article.summary, cfsqltype = "cf_sql_nvarchar", maxlength = 1000, null = !len(arguments.article.summary) },
      body = { value = arguments.article.body, cfsqltype = "cf_sql_longnvarchar" },
      status = { value = arguments.article.status, cfsqltype = "cf_sql_nvarchar", maxlength = 20 },
      updatedBy = { value = arguments.article.updatedBy, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.article.updatedBy) }
    };

    if (articleId GT 0) {
      params.articleId = { value = articleId, cfsqltype = "cf_sql_integer" };

      queryExecute(
        "
          UPDATE dbo.Articles
          SET
            Slug = :slug,
            Title = :title,
            SeoTitle = :seoTitle,
            MetaDescription = :metaDescription,
            CanonicalUrl = :canonicalUrl,
            Summary = :summary,
            Body = :body,
            Status = :status,
            UpdatedAt = SYSUTCDATETIME(),
            PublishedAt = #publishedAtSql#,
            UpdatedBy = :updatedBy
          WHERE ArticleID = :articleId
        ",
        params,
        { datasource = variables.dsn }
      );

      return articleId;
    }

    params.createdBy = { value = arguments.article.updatedBy, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.article.updatedBy) };

    var result = queryExecute(
      "
        INSERT INTO dbo.Articles (
          Slug,
          Title,
          SeoTitle,
          MetaDescription,
          CanonicalUrl,
          Summary,
          Body,
          Status,
          PublishedAt,
          CreatedBy,
          UpdatedBy
        )
        OUTPUT INSERTED.ArticleID
        VALUES (
          :slug,
          :title,
          :seoTitle,
          :metaDescription,
          :canonicalUrl,
          :summary,
          :body,
          :status,
          CASE WHEN :status = 'published' THEN SYSUTCDATETIME() ELSE NULL END,
          :createdBy,
          :updatedBy
        )
      ",
      params,
      { datasource = variables.dsn }
    );

    return result.ArticleID[1];
  }

}
