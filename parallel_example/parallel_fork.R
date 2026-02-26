library(purrr)
library(parallelMap)

target <- function(x){
  if (x < 0) {
    return(0)
  } else {
    return(exp(-x))
  }
}

#This is an MCMC routine to sample from a distribution proportional to the target
easyMCMC <- function(niter, startval, proposalsd) {
  x <- rep(0, niter)
  x[1] <- startval
  for (i in 2:niter) {
    currentx <- x[i - 1]
    proposedx <- rnorm(1, mean = currentx, sd = proposalsd)
    A <- target(proposedx) / target(currentx)
    if (runif(1) < A) {
      x[i] <- proposedx
    } else {
      x[i] <- currentx
    }
  }
  return(x)
}

#### create multiple starting values, 4 in total. these will run these in parallel
startVals <- Map(function(val) return(startval = val),c(0.5,1.5,2.5,3))

#### When there are parameters to keep fixed use functional programming concept
#### 'partial application' using purrr library in R
easyModel <- partial(easyMCMC,
                     niter = 100000,
                     proposalsd = 1)

f0 <- Sys.time()
#### preparing multicore fork parallelisation
parallelStart(mode="multicore",cpus = 4,reproducible = FALSE)
#### parallel execution step
result <- parallelMap(function(startval) return(easyModel(startval=startval)),startVals)
parallelStop()
f1 <- Sys.time()
f1-f0


s0 <- Sys.time()
#### preparing socket parallelisation
parallelStart(mode="socket",cpus = 4,reproducible = FALSE)
#### parallel execution step
# may need to load libs in socket mode with parallelLibrary()
# need to export copies of our objects to the worker processes
parallelExport("easyModel","target","startVals")
result2 <- parallelMap(function(startval) return(easyModel(startval=startval)),startVals)
parallelStop()
s1 <- Sys.time()
s1-s0





