######### DATA PREPARATION ########

install.packages("goldfish")
install.packages("dplyr")

library(goldfish)
library(dplyr)

# Load built-in dataset from goldfish

# Loads three raw R data frames from the MIT Human Dynamics Lab   study
# 1) actors: A table of 84 students living in a university                  dormitory, including attributes like floor (which              dormitory floor they live on) and gradeType                    (whether they are freshmen, sophomores, etc.).

# 2) calls: A timestamped log of phone calls between students             (time, sender, receiver).

# 3) friendship: A timestamped log of longitudinal survey                       responses showing when student i reported                      student j as a friend (time, sender,                           receiver, replace).


data("Social_Evolution")

# 1) Define the Nodeset (84 dormitory residents)
actors <- defineNodes(nodes = actors)

# 2) Define Dependent Event Stream (time-stamped phone calls)
calls_net <- defineNetwork(nodes = actors, directed = TRUE)

calls_net <- linkEvents(x = calls_net, changeEvent = calls,                 nodes = actors)

calls_dep <- defineDependentEvents(events = calls,
             nodes = actors, defaultNetwork = calls_net)

# 3) Define Dynamic Covariate Network (longitudinal friendship survey waves)

friendship_net <- defineNetwork(nodes = actors, 
                                directed = TRUE)

friendship_net <- linkEvents(x = friendship_net,
  changeEvent = friendship, nodes = actors)
