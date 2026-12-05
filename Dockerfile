FROM node:22-alpine
# Create a user with permissions to run the app
#-S -> create a system user
#-G -> add the user to a group
# This is done to avoid running the app as root
# If the app is run as root, any vulnerabilities in the app can be exploited to gain access to the host system
# It's a good practice to run the app as a non-rooter user
RUN addgroup app && adduser -S -G app app
# set the user to run the app
USER app
# set the working directory to /app
WORKDIR /app
# copy package.json and package-lock.json to the working directory
# This is done before copying the rest of the files to take advantage of Docker's cache
# If the package.json and package-lock.json files haven't changed, Docker will use the cached dependencies
COPY package*.json ./
# sometimes the ownership of the files in the working directory is changed to root
# and thus the app can't access the files and throws an error -> EACCES: permissions denied
# to avoid this, change the ownership of the file to the root user
USER root
# change the ownership of the files in the working directory to the app user
# Chown -R <user>:<group> <directory>
# Chown command changes the user and /or group ownership of the gibem file.
RUN chown -R app:app .
# change the user back to app
USER app
# install the dependencies
RUN npm install
# copy the rest of the files to the working directory
COPY . .
# expose port 5173 to tell Docker that the container listens on the specified network ports at runtime
EXPOSE 5173
# command to run the app
CMD ["npm", "run", "dev", "--", "--host"]
