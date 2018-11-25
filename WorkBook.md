You can find up to date versions of this workbook and supporting material
at https://github.com/alecthegeek/DockerSimpleDemo

## Setup

* Linux: Install Docker CE for your Linux distribution  from https://store.docker.com/search?offering=community&operating_system=linux&q=&type=edition (NOTE: don't use default pkg)

* macOS: Install Docker for Mac from https://store.docker.com/editions/community/docker-ce-desktop-mac or use `brew cask install docker`

* Windows 10 Pro/Enterprise: Install Docker for Windows from https://store.docker.com/editions/community/docker-ce-desktop-windows
* Windows 7/8/10 Home: Install Docker Toolbox from https://docs.docker.com/toolbox/toolbox_install_windows
    Note for Windows users: Set to "Linux Containers" in system tray icon


Helpful videos here https://www.bretfisher.com/installdocker/

If you have problems prior to the workshop ping me on twitter as @alecthegeek, at least one day before the workshop please.

These setup instruction are adapted from https://velocityconf18.bretfisher.com/intro-fullday.yml.html#2. More details from https://velocityconf18.bretfisher.com/intro-fullday.yml.html#18.

Thanks to @bretfisher and @jpetazzo for writing these setup instructions and saving me a lot of time.

__Note: Some of the following commands need to an active network connection to connect to the Docker registry__


__NOTE__: These examples do no document all the options dand the explaoination are not exhustive. You should have
the Docker documetation handy. For example https://docs.docker.com/engine/reference/commandline/container/ and 
https://docs.docker.com/engine/reference/commandline/image/

## Test your setup

From the command prompt run the following commands

* `docker version`
* `docker run hello-world`

If you get errors ask your partner or the workshop facilotors for help

## Pulling an image from the Docker Hub regestry

* `docker image pull alpine`

This will download the official image for Alpine Linux, it will default to the version tagged with the string "latest"

## Running the image we pulled from Hub

* `docker run -it --name myAlpine alpine`

### Bonus: What happens when we run an image we have not pulled into out local cache?

* Delete the image we downloaded `docker image rm -f alpine`
* Now try and run the image again `docker run -it --name myAlpine alpine`

If the image is not in our local cache then it will get automatically downloaded.
So we in simple dev environments we might not often use `docker image pull ...`

## What's in an image?

* `docker image inspect alpine|less`

Lots of information so it can be confusing, but look for the values for `Cmd` and `Env`.

Note: Passing value via the Environment is one of the ways we pass config information
into a container at startup.

Some handy versions of the inpect command

* `docker image inspect alpine --format '{{.ContainerConfig.Cmd}}'`
* `docker image inspect alpine --format '{{.ContainerConfig.Env}}'`

## Let's start a container and look inside

* Make sure the container does not exist with `docker container rm -f myAlpine`
* Run the a container in deamon mode `docker container run -d --name myAlpine alpine`
* What is the state of our running container? `docker container ls`. Oops -- no container!
* Try the `-a` (all) flag `docker container ls -a`. Our container existed as soon as it started because it was in deamon mode and bash exited with no terminal input
* Let's connect to the container with `docker container attach myAlpine`
* Now let's inspect the running container with `docker container inspect myAlpine|less`

It's tedious to keep typing `docker container ...` and `docker image ...`. Let's create some alises to make life easier

* `alias doci="docker image"`
* `alias docc="docker container"`

The rest of these examples assume you have created these aliases defined.

## Reading container logs

* Tidy up from last exercise `docc rm -f myApline`
* Start an image

`docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1)) ; do sleep 5 ; done'`

This container will keep going "forever", printing out integers every five seconds to the container standard out (stdout).
We can see the log ouput with the `docker container logs` command, .e.g.

* `docc logs --follow myAlpine`

NOTE: Docker expects containers to write log messages to stdout or stderr. It's common pattern for the last command in a process startup script (started by the CMD or ENTRYPOINT entries) is to tail the application log to stdout after starting the main container process.

## So what is the lifecycle of a container?

* Tidy up from last exercise `docc rm -f myApline`
* Let's see what's running `docc ls -a`, should be an empty list
* Start a container with

`docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1)) ; do sleep 5 ; done'`

* What is the state of the container?
    * `docc inspect {{.State.Status}} myAlpine`
    * `docc ls`

    In both cases the state should be `run`

* Stop the cotnainer with `docc stop myAlpine`
* What is the state? Run the two commands we ran previosuly. We get different results
* Try the `-a` option on `ls`. `docc ls -a` and we can see the stopped container. So generally you want to `... ls -a`

Why hasn't the container dissappered? We can now do some diagnotics on the container file system because the cotainer still exists.

* Attach to the stpped container and have a look around. `docc attach myAlpine bash` (exit the container shell when finised)
* Look at the logs `docc logs myAlpine`

Now let's really close the container

* `docc rm myApline`
* Now `ls -a` and `inspect` show the container really has gone. __This includes any changes the container made to the file system__.

TIP: One we are happy we don't need to access to the container after it's stopped we can pass the `--rm` option to `docc run ...`.

* `docc run -d --rm --name myAlpine alpine`

Thwe container has no command to run so it should exit emmeduielyt and the container removed. You can verify this with the `inspect` and `ls -a` commands

TIP: After stopping a conainer with `docc stop ...` you can use `docc start ...` to make it active again.

