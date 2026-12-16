# Twitter Entity Sentiment Analysis

**Live app:** https://samikshaa.shinyapps.io/twitter-sentiment/
**Report:** https://YOUR-GITHUB-USERNAME.github.io/twitter-sentiment-analysis/

Which games and brands get the most negative reactions on Twitter, and can we predict the sentiment of a tweet toward an entity?

## Dataset
Twitter Entity Sentiment Analysis (Kaggle): about 70,000 tweets across 32 entities (games and brands), labeled Positive, Negative, Neutral or Irrelevant. The raw data is not included in this repository; download it from Kaggle.

## Method
- Cleaned the text in R (removed missing text, duplicates, links, mentions and punctuation)
- Explored sentiment by entity and the top words for each sentiment
- Trained a regularized multinomial logistic regression on TF-IDF text features plus entity
- Split the data by tweet Id so near-duplicate tweets never appear in both training and test sets

## Key findings
- Negativity varies widely by entity: MaddenNFL has the highest share of negative tweets (72%) and RedDeadRedemption the lowest (13.5%)
- Final model: accuracy 0.502, macro F1 0.467 on a leakage-safe split
- Top words show clear praise and complaint language

## Charts
![Sentiment by entity](outputs/sentiment_by_entity_sorted.png)
![Top words](outputs/model_top_words_final.png)

## Files
- `report.Rmd`: full analysis (knits to `report.html`)
- `app/App/`: Shiny app that predicts the sentiment of a tweet
- `outputs/`: charts

## Limitations
Sarcasm and very short tweets are hard for word-based models, labels may contain noise, and accuracy is about 50%, so the app is a demo rather than a verdict.

## Tools
R, tidyverse, tidytext, tidymodels, textrecipes, glmnet, Shiny