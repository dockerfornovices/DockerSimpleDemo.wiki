You can find up to date versions of this workbook and supporting
material at https://github.com/alecthegeek/DockerSimpleDemo

A copy of this workbook is also available on Google Drive. Feel free to
make a copy and add your own notes.

https://docs.google.com/document/d/11iyiWYhJMXtPJ\_pydMUQWUNrEyUpxR34QJxrjovKs6A/edit?usp=sharing

Introduction
============

You should have a working Docker environment. Follow the instructions in
the \[\[SetUp\]\] section.

**NOTE**: These examples do not document all the options and the
explanations are not exhaustive. You should have the Docker
documentation handy as you try to understand the what is happening. For
example https://docs.docker.com/engine/reference/commandline/container/
and https://docs.docker.com/engine/reference/commandline/image/

All these examples use the Docker command line interface and you will
need to open a terminal with access to the `docker` command.

This workbook is written for people attending the related "Docker for
Novices" workshop. It can also be used as a standalone resource.

Before starting the workbook download the files from the companion [Git
repo](https://github.com/alecthegeek/DockerSimpleDemo) (you can clone
the repo or download a zip version). At the current time make sure you
are using the `lca2019` branch. Note: The applicable The branch will
change in the future.

What is the lifecycle of a container?
=====================================

Activity 1. Pulling an image from the Docker Hub registry
---------------------------------------------------------

-   `docker image pull alpine:latest`

This will download the official image for Alpine Linux from Docker Hub,
specifically the version tagged with the string "latest".

Notes:

-   [Docker Hub](https://hub.docker.com/) is a public registry of many,
    many, images you can download and use.

-   It's an anti pattern not supply the image tag. It is an optional
    field, and wil default to `latest`, but you should always supply an
    explicit tag.

-   The tag `latest` is not guaranteed to be the latest version. It's
    just the default tag, and by convention is should be the latest
    production version of a container image.

Activity 2. What's in a Docker image?
-------------------------------------

-   `docker image inspect alpine|less`

Lots of information, so it can be confusing, but look for the values for
`Cmd` and `Env` metadata .

(In case you forgot the search command in `less` it's the `/` character)

Note: Passing value via the Environment (Env metadata) is one of the
ways we pass config information into a container at startup. There are
multiple values for Cmd and Env because of the way that images are build
up from layers. The commands below resolve this ambiguity.

Some handy versions of the inspect command

-   `docker image inspect alpine --format '{{.ContainerConfig.Cmd}}'`
-   `docker image inspect alpine --format '{{.ContainerConfig.Env}}'`

Activity 3. Run a container using the image we pulled from Docker Hub
---------------------------------------------------------------------

-   `docker container run -it --name myAlpine alpine`

The `-it` options connects the container to your terminal session. Refer
to the
[documentation](https://docs.docker.com/v17.09/edge/engine/reference/commandline/container_run/#options)
for more details

You can now type Linux shell commands at the container shell prompt.

Type `exit` to stop the container and then type
`docker container rm myAlpine` to remove the container.

### Activity 3.1. Bonus: What happens when we run an image we have not pulled into out local cache?

-   Delete the image we downloaded `docker image rm -f alpine` (the `-f`
    forces the image to be removed, which means any related containers
    are shut down first if needed)
-   Now try and run the image again
    `docker run -it --name myAlpine alpine`

If the image is not in our local cache then it will get automatically
downloaded, in simple development environments we don't often use
`docker image pull ...`

Activity 4. Let's start a container and look inside
---------------------------------------------------

-   Make sure the container does not exist with
    `docker container rm -f myAlpine` (assuming you started the
    container oriinally with the option `--name myAlpine`)
-   Run the a container in interactive mode
    `docker container run -it --name myAlpine alpine`
-   At the container shell prompt type `exit`
-   What is the state of our container? `docker container ls`.
    Apparently no container, except that is not true
-   Try the `-a` (all) flag, as follows `docker container ls -a`. Our
    container exited as soon as we typed `exit` at the shell prompt
-   Let's move to container to the run state with
    `docker container start -ia  myAlpine`
-   Now inspect the running container with
    `docker container inspect myAlpine|less` in another terminal

It's tedious to keep typing `docker container ...` and
`docker image ...` so let's make life easier with some aliases.

-   `alias doci="docker image"`
-   `alias docc="docker container"`

The rest of these examples assume you have created these aliases.

Activity 5. Reading container logs
----------------------------------

-   Tidy up from last exercise `docc rm -f myApline`
-   Start an image

`docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1)) ; do sleep 5 ; done'`

This container will keep going "forever", printing out integers every
five seconds to the container standard out (stdout). We can see the log
ouput with the `docker container logs` command, .e.g.

-   `docc logs --follow myAlpine`

NOTE: Docker expects containers to write log messages to stdout or
stderr. It's a common pattern for the last command in a process startup
script (started by the CMD or ENTRYPOINT entries) to tail the
application log to stdout after starting the main container process.

Activity 6. So what is the lifecycle of a container?
----------------------------------------------------

-   Tidy up from last exercise `docc rm -f myApline`
-   Let's see what's running `docc ls -a`, should be an empty list (more
    on the `-a` option in a minute)
-   Start a container with

`docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1)) ; do sleep 5 ; done'`

-   What is the state of the container?
    -   `docc inspect --format {{.State.Status}} myAlpine`
    -   `docc ls`

    In both cases the state should be `run`

-   Stop the container with `docc stop myAlpine`
-   What is the state? Run the two commands we ran previosuly. We get
    different results
-   Try the `-a` option on `docc ls`, i.e. `docc ls -a` and we can see
    the stopped container. So generally you want to use `docc ls -a`

Why dosne't the container just vanish when we stop it? There are a few
useful things we can do with a stopped container:

-   Access the contents of the container's modified file system. For
    example see the `docker container export` command.
-   Look at the logs `docc logs myAlpine`

-   Restart the container with `docc start myAlpine`

-   Attach to the container and see the terminal output.
    `docc attach myAlpine` (hit Ctrl-C when finished)

Now let's really close the container

-   `docc rm myAlpine`
-   Now `ls -a` and `inspect` show the container really has gone. **This
    includes any changes the container made to the file system**,
    because container file systems are not persistant.

TIP: One we are happy we don't need to access to the container after
it's stopped we can pass the `--rm` option to `docc run ...`.

-   `docc run -d --rm --name myAlpine alpine`

The container has no command to run so it should exit emmeduielyt and
the container removed. You can verify this with the `inspect` and
`ls -a` commands

TIP: After stopping a container with `docc stop ...` you can use
`docc start ...` to make it active again.

Making Containers communicate with the outside world
====================================================

-   Publishing Network Ports
-   Using Bind Mounts
-   Passing environment values at when starting a container (part of the
    following section)

Activity 7. Publishing Network Ports
------------------------------------

During this workshop we don't have time to cover Docker networking, but
it's important to have a basic understanding on how to use port mapping.

The idea is that we can access a network service in our container by
exposing the correct IP port on the Docker container. An example should
help make this clear

I've created a simple Docker image that runs a Go API server.

(Side Note: the Dockefile for this shows how to use the Builder pattern
to substantially reduce the final image)

The API server responds to API calls on port 80. So normally we could
get an intresting result by running the API server on our local
workstation and then running and HTML get on the correct URL. For
example

Pull and run the container as follows

`docker container run -p 8089:8000 --rm -d alecthegeek/api-server:latest`

The server code on the container exposes the API on port 8000.

The `-p` option maps the container port to port 8089 on the host
interfaces (IP address 0.0.0.0)

Test with by running curl or your browser against the url
`http://0.0.0.0:8089/people`. For exmaple with curl

    curl -v http://0.0.0.0:8089/people

You can also test the API with a browser on the same URL.

Activity 8. Using Bind Mounts to preserve file system changes
-------------------------------------------------------------

So let's create a very simple Lua development environment and start
coding.

1.  On your work station operating system create a development
    directory, e.g. `mkdir  luaCode`
2.  Copy some Lua code into your new directory (this has already been
    done in the supplied examples)
3.  Start your development container with the `-v` paramater using the
    simple Lua development environment I created

<!-- -->

    docker container run --rm -it -v $PWD/luaCode:/code --name myLuadev alecthegeek/lua-dev:latest

4.  On your workstation (not in your container) start up your favourite
    code editor so you edit the Lua code
5.  Run the the Lua code on the container (`./example1.lua`) and fix the
    bug in your editor, save and retest.

Creating our own custom Docker images
=====================================

There are lots and lots of Docker images around the Internet. But
sometimes you need something different. Let's build our own images

Activity 9. Building Images and Passing environment values to our container
---------------------------------------------------------------------------

Suppose we want a small Lua development environment, similiar to one I
provided but with access to the last three major versions of Lua. We can
create one by building our own image and then select the Lua version we
need when we start the container.

1.  Create a dockerfile, you could use the default name (`Dockerfile`),
    but I'll use the name `lua.dockerfile` (using the `.dockerfile`
    suffix convention is always recommended) with the following contents

<!-- -->

    FROM alpine:latest

    # Build this image with "docker image build -f luaV2.dockerfile  --tag luadev ."
    # then run with "docker container run --rm -it --name myLuadev luadev"

    LABEL maintainer  "Alec Clews <alecclews@gmail.com>"
    LABEL description "Linux with many versions of Lua"

    RUN apk add --no-cache lua5.1 lua5.2 lua5.3

    COPY lua.profile /root/.profile # .profile will configure Lua version at container startup

    CMD "/bin/sh", "-l"

2.  Create a new empty directory that will contain **only** the files
    needed to build your container e.g. `mkdir luaV2`
3.  At run time we want a .profile file that will set up the correct lua
    version depening on the environement variable `$LUA_VERSION`. That
    file needs to be in the `luav2` directory
4.  Now build
    `docker image build -f luaV2.dockerfile  --tag luadev:0.1 luadevContext`
5.  Use the `docker image inspect ...` to verify the value of the lables
    `maintainer` and `description`
6.  Test the image with
    `docker container run --rm -it -v $PWD/luaCode:/code -e "LUA_VERSION=5.2" --name myLuaDev luadev:0.1`

So you created a custom Docker image for your specific requirements
which you can run whenever you need it.

There are a few things that are not optimal wih this build

1.  It uses the Lua versions supplied in the Alpine package repo, which
    is probably not the one we need
2.  We will need to add some additional Lua libraries to do any useful
    work
3.  Everything is done under the root account

Activity 10. Images and Docker files on Docker Hub
--------------------------------------------------

Browse [Docker Hub](https://hub.docker.com/) were you can find lots of
pre-build images ready for you to use.

You can search for images that have Lua and look at the Dockerfile used
to create the image. For example this
[Dockerfile](https://hub.docker.com/r/abaez/lua/~/dockerfile/) by
[Alejandro Baez](https://github.com/abaez) will build Lua from source,
which is a common pattern when creating images.

Activity 11. Taking your Docker images to the next level
--------------------------------------------------------

\#TODO Discuss ARG and ENV.

Activity 12. Tying it all together with Docker Compose
------------------------------------------------------

\#TODO
