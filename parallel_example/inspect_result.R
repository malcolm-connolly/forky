#inspect the results, some optional commands

#notice the first entry of each chain are the startval parameters
result[[1]] |> head()
result[[2]] |> head()
result[[3]] |> head()
result[[4]] |> head()


par(mfrow = c(2,2))
for(i in 1:4){
  result[[i]] |> hist(freq = FALSE,
                      main = paste0("Histogram of result ",i))
}

#combine results by unlisting
par(mfrow = c(1,1))
result |> unlist() |> hist(freq = FALSE, main = "Histogram all chains")