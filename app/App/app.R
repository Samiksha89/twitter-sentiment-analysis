library(shiny)
library(tidyverse)
library(tidymodels)
library(textrecipes)
library(glmnet)
library(stopwords)

fit <- readRDS("model.rds")
summ <- read_csv("entity_summary.csv", show_col_types = FALSE)
entities <- sort(unique(summ$Entity))

sent_cols <- c(Positive = "#2E8B57", Negative = "#D1495B",
               Neutral = "#8D99AE", Irrelevant = "#EDAE49")

clean_text <- function(x) {
  x |>
    str_to_lower() |>
    str_remove_all("http\\S+|@\\w+|#") |>
    str_remove_all("[^a-z\\s]") |>
    str_squish()
}

ui <- fluidPage(
  titlePanel("Twitter Entity Sentiment Analysis"),
  tabsetPanel(
    tabPanel("Predict a tweet",
             br(),
             sidebarLayout(
               sidebarPanel(
                 selectInput("entity", "Game or brand", choices = entities),
                 textAreaInput("text", "Tweet text", rows = 4,
                               placeholder = "Type a tweet here..."),
                 actionButton("go", "Predict sentiment", class = "btn-primary"),
                 br(), br(),
                 helpText("The model reaches about 50% accuracy on unseen tweets,",
                          "so treat results as a demo, not a verdict.")
               ),
               mainPanel(
                 h3(textOutput("verdict")),
                 plotOutput("probs", height = 300)
               )
             )
    ),
    tabPanel("Explore an entity",
             br(),
             sidebarLayout(
               sidebarPanel(selectInput("entity2", "Game or brand", choices = entities)),
               mainPanel(plotOutput("entity_plot", height = 350))
             )
    )
  )
)

server <- function(input, output) {
  
  result <- eventReactive(input$go, {
    txt <- clean_text(input$text)
    validate(need(nchar(txt) > 0, "Please type a tweet with some words in it."))
    new <- tibble(Text = txt, Entity = input$entity)
    predict(fit, new, type = "prob") |>
      pivot_longer(everything(), names_to = "Sentiment", values_to = "prob") |>
      mutate(Sentiment = str_remove(Sentiment, "^\\.pred_"))
  })
  
  output$verdict <- renderText({
    r <- result()
    top <- r |> slice_max(prob, n = 1)
    paste0("Predicted: ", top$Sentiment, " (", round(100 * top$prob), "%)")
  })
  
  output$probs <- renderPlot({
    result() |>
      ggplot(aes(reorder(Sentiment, prob), prob, fill = Sentiment)) +
      geom_col(show.legend = FALSE, width = 0.7) +
      scale_fill_manual(values = sent_cols) +
      scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
      coord_flip() +
      labs(x = NULL, y = "Probability") +
      theme_minimal(base_size = 14)
  })
  
  output$entity_plot <- renderPlot({
    summ |>
      filter(Entity == input$entity2) |>
      ggplot(aes(reorder(Sentiment, share), share, fill = Sentiment)) +
      geom_col(show.legend = FALSE, width = 0.7) +
      scale_fill_manual(values = sent_cols) +
      scale_y_continuous(labels = scales::percent) +
      coord_flip() +
      labs(title = paste("Sentiment toward", input$entity2),
           x = NULL, y = "Share of tweets") +
      theme_minimal(base_size = 14)
  })
}

shinyApp(ui, server)
