



# Docker Workbook

This workbook provides a set of easy to follow activities to support
@alecthegeek’s “Docker for Novices” workshop.

You can find up to date versions of this workbook and supporting
material at https://github.com/alecthegeek/DockerSimpleDemo

A copy of this workbook is also available on Google Drive. Feel free to
make a copy and add your own
notes.

https://docs.google.com/document/d/11iyiWYhJMXtPJ\_pydMUQWUNrEyUpxR34QJxrjovKs6A/edit?usp=sharing

# Introduction

You will need a working Docker environment. Follow the instructions in
the [SetUp](https://github.com/alecthegeek/DockerSimpleDemo/wiki/SetUp)
section.

**NOTE**: These examples do not document all the options and the
explanations are not exhaustive. You should have the Docker
documentation handy as you try to understand what is happening. For
example https://docs.docker.com/engine/reference/commandline/container/
and https://docs.docker.com/engine/reference/commandline/image/

All these examples use the Docker command line interface and you will
need to open a terminal with access to the `docker` command.

This workbook is written for people attending the related “Docker for
Novices” workshop. It can also be used as a standalone resource.

Before starting the workbook download the files from the companion [Git
repo](https://github.com/alecthegeek/DockerSimpleDemo) (you can clone
the repo or download a zip version). At the current time make sure you
are using the `lca2019` branch. Note: The material will be merged to the
master branch soon.

# Basic operations

## Activity 1. Pull an image from the Docker Hub registry

  - `docker image pull alpine:latest`

This will download the official image for Alpine Linux from Docker Hub,
specifically the version tagged with the string “latest”.

Notes:

  - [Docker Hub](https://hub.docker.com/) is a public registry of many,
    many, images you can download and use.

  - When pulling images from the command line, it’s common to omit the
    tag and assume the default `latest`. However when specifiying images
    for deployment (e.g. in a Docker file) then the version tag should
    always be present.

  - The tag `latest` is not guaranteed to be the latest version. It’s
    just the default tag, and by convention it is usually the latest
    production version of a container image. But this is not a garentee.

## Activity 2. What’s in a Docker image?

  - `docker image inspect alpine|less`

There is a lot of information, so it can be confusing, but as an example
look for the values for `Cmd` and `Env` metadata.

Remember the search command in `less` is the `/` character.

Note: Passing value via the Environment (Env metadata) is one of the
ways we pass config information into a container at start-up. There are
multiple values for Cmd and Env because of the way that images are build
up from layers. The commands below resolve this ambiguity.

Some handy versions of the inspect command

  - `docker image inspect alpine --format '{{.ContainerConfig.Cmd}}'`
  - `docker image inspect alpine --format '{{.ContainerConfig.Env}}'`

## Activity 3. Run a container pulled from Docker Hub

  - `docker container run -it --name myAlpine alpine`

The `-it` options (interactive and terminal) connect the container to
your terminal session. Refer to the
[documentation](https://docs.docker.com/v17.09/edge/engine/reference/commandline/container_run/#options)
for more details

You can now type Linux shell commands at the container shell prompt.

Type `exit` to stop the container and then type `docker container rm
myAlpine` to remove the container.

### Activity 3.1. Run an image not pulled into the local cache?

  - Delete the image we downloaded `docker image rm -f alpine` (the `-f`
    forces the image to be removed, which means any related containers
    are shut down first if needed)
  - Now try and run the image again `docker run -it --name myAlpine
    alpine`

If the image is not in our local cache then it will get automatically
downloaded, in simple development environments we don’t often use
`docker image pull ...`

## Activity 4. Start a container and look inside

  - Make sure the container does not exist with `docker container rm -f
    myAlpine` (assuming you started the container with the option
    `--name myAlpine`)
  - Run the container in interactive mode `docker container run -it
    --name myAlpine alpine`
  - At the container shell prompt type `exit`
  - What is the state of our container? Running the command`docker
    container ls` apparently shows no container, except that is not true
  - Try the `-a` (all) flag, as follows `docker container ls -a`. Our
    container exited as soon as we typed `exit` at the shell prompt
  - Let’s move the container to the run state with `docker container
    start -it myAlpine`
  - Now, in another terminal session, inspect the running container with
    `docker container inspect myAlpine|less`

It’s tedious to keep typing `docker container ...` and `docker image
...` so let’s make life easier with some aliases.

  - `alias doci="docker image"`
  - `alias docc="docker container"`

The rest of these examples assume you have created these aliases.

# Container life cycle

## Activity 5. State is run

  - Tidy up from last exercise `docc rm -f myApline`
  - Let’s see what’s running `docc ls -a`, should be an empty list (more
    on the `-a` option in a minute)
  - Start a container with

`docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1))
; do sleep 5 ; done'`

  - What is the state of the container?
      - `docc inspect --format {{.State.Status}} myAlpine`
      - `docc ls`
    In both cases the state should be `run`

## Activity 6. State is exited

  - Stop the container with `docc stop myAlpine`
  - What is the state? Run the two commands we ran previously. We get
    different results
  - Try the `-a` option on `docc ls`, i.e. `docc ls -a` and we can see
    the stopped container. So generally you want to use `docc ls -a`

Why doesn’t the container just vanish when we stop it? There are a few
useful things we can do with a stopped container:

  - Access the contents of the container’s modified file system. For
    example see the `docker container export` command.

  - Look at the logs `docc logs myAlpine`

  - Restart the container with `docc start myAlpine`

  - Attach to the container and see the terminal output. `docc attach
    myAlpine` (hit Ctrl-C when finished)

## Activity 7. Remove the container

Now let’s really get rid of the container

  - `docc rm myAlpine`
  - Now `ls -a` and `inspect` show the container really has gone. **This
    includes any changes the container made to the file system**,
    because container file systems are not persistent.

TIP: One we are happy we don’t need to access to the container after
it’s stopped we can pass the `--rm` option to `docc run ...`.

  - `docc run -d --rm --name myAlpine alpine`

The container has no command to run so it should exit immediately and
the container removed. You can verify this with the `inspect` and `ls
-a` commands

TIP: After stopping a container with `docc stop ...` you can (usually)
use `docc start ...` to make it active again.

# Containers communicating with the outside world

  - Publishing Network Ports
  - Using Bind Mounts
  - Passing environment values at when starting a container
  - Saving information in the container log

## Activity 8. Publishing Network Ports

Note the files for this Activity are located in the subdirectory
`FileSetA`.

If you have downloaded or cloned the repo to your local machine then
make `FileSetA` your current working directory, these commands will then
work without change.

During this workshop we don’t have time to cover Docker networking, but
it’s important to have a basic understanding of how to use port mapping.

Port Mapping allows a container to expose a network end point by
exposing an IP port on the Docker container via a port on the Docker
host. An example should help make this clear

I’ve created a simple Docker image that runs a Go API server.

(Side Note: the Dockefile for this example shows how to use the Builder
pattern to substantially reduce the final image size)

The API server responds to API calls on port 80. So normally we can get
an interesting result by running the API server on our local workstation
and then hitting the server with HTML GET request on the correct URL.
For example

Pull and run the container as follows

`docker container run -p 8089:8000 --rm -d
alecthegeek/api-server:latest`

The server code on the container exposes the API on port 8000.

The `-p` option maps the container port to port 8089 on the host
interfaces (IP address 0.0.0.0)

Test with by running curl or your browser against the url
`http://0.0.0.0:8089/people`. For example with curl

    curl -v http://0.0.0.0:8089/people

Note: Depending on your Docker environment you may need to use

    curl -v http://127.0.0.1:8089/people

You can also test the API with a browser on the same URL.

## A note about Bind Mounts and Volumes

Bind Mounts and Volume Mounts are two very similar features, but they
serve a different purpose. Historically they both use the `-v` option
and expose persistent information to the container so it can be
confusing.

  - Volume Mounts are used to provide persistent data storage for
    containers. For example data files/databases, configuration files
    etc. Any information that needs to survive across container
    restarts. Volume mounts should now be configured with the `--mount`
    option

  - Bind Mounts allow the container to see files located on the host
    file system. They are useful for giving containers access to source
    code or other resources during development. Bin Mounts should
    **not** be used in production systems.

“Tip: New users should use the –mount syntax. Experienced users may be
more familiar with the -v or –volume syntax, but are encouraged to use
–mount, because research has shown it to be easier to use.” The Docker
Docs
website(https://docs.docker.com/storage/bind-mounts/\#choosing-the–v-or—mount-flag)

We will use the `--mount` option in the following
examples.

## Activity 9. Using Bind Mounts to share source code live with the container

Note the files for this Activity are located in the subdirectory
`FileSetB`.

If you have downloaded or cloned the repo to your local machine then
make `FileSetB` your current working directory, these commands will then
work without change.

So let’s use a very simple Lua development environment and start coding.

1.  On your work station operating system create a development
    directory, e.g. `mkdir luaCode`

2.  Copy some Lua code into your new directory (this has already been
    done in the supplied examples. If you are in the root of the project
    repo the following commands should work “as is”)

3.  Start your development container with the `-v` parameter using the
    simple Lua development environment provided for
        you
    
        docker container run --rm -it --mount type=bin,source=$PWD/luaCode,destination=/code --name myLuadev alecthegeek/lua-dev:latest

4.  On your workstation (not in your container) start up your favourite
    code editor so you edit the Lua code

5.  Run the the Lua code on the container (`./example1.lua`) and fix the
    bug in your editor, save and retest.

## Activity 10. Using Named Volumes to preserve data

**NOTE**: Depending on time pressure consider completing this activity
after the workshop is finished.

Volumes are an important and potentially complex topic, this activity
shows how to create and use Named Volumes only. More information on
volumes and how to manage them at
https://docs.docker.com/storage/volumes/.

Note the files for this Activity are located in the subdirectory
`FileSetC`. If you have downloaded or cloned the repo to your local
machine then make `FileSetC` your current working directory, these
commands will work without change.

This activity used Docker Volumes to preserve a database file. For speed
and convenience we are using SQLite, however the principles are
identical for all data storage methods.

Note: With this approach we do not use the `VOLUME` command in the
Dockerfile. It is simply a matter of passing the correct `--mount`
option to `docker container run ...`

    docker container run --rm -it --name sqlite-demo \\
    --mount type=volume,source=dbstore,destination=/data alecthegeek/sqlite:0.1

Now to show volumes in action

1.  The database is
    empty

<!-- end list -->

    docker container run --rm -it --mount source=dbstore,target=/data   alecthegeek/sqlite:0.1 ls /data
    docker container run --rm -it --mount source=dbstore,target=/data   alecthegeek/sqlite:0.1 sqlite3 /data/db.sqlite 

create table t1 (c1 varchar(20));

insert into t1 values (‘hello’);

## Activity 11. Passing environment values at when starting a container

Next we are going to use a slightly more complicated image that will
allow us to test our Lua code under different versions of the Lua
intepreter.

The image takes and “argument” in the form of a enviroment variable that
configures the version we need when the container starts.

We can see this quite simply by running the image as follows

## Activity 12. Reading container logs

  - Tidy up from previous actovities `docc rm -f myApline`
  - Start an
    image

<!-- end list -->

    docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1)) ; do sleep 5 ; done'

This container will keep going “forever”, printing out integers every
five seconds to the container standard out (`stdout`).

But we started the container in detached mode (`-d` option), so we can’t
see the logs.

But we can see the log ouput with the `docker container logs` command,
.e.g.

  - `docc logs --follow myAlpine`

NOTE: Docker expects containers to write log messages to stdout or
stderr. It’s a common pattern for the last command in a Docker startup
script (started by the CMD or ENTRYPOINT entries) to connect the
application log to stdout after starting the main container process.

# Creating our own custom Docker images

There are lots and lots of Docker images around the Internet. But
sometimes you need something different. Let’s build our own
images

## Activity 13. Building Images and Passing environment values to our container

Suppose we want a small Lua development environment, similiar to one I
provided but with access to the last three major versions of Lua. We can
create one by building our own image and then select the Lua version we
need when we start the container.

1.  Create a dockerfile, you could use the default name (`Dockerfile`),
    but I’ll use the name `lua.dockerfile` (using the `.dockerfile`
    suffix convention is always recommended) with the following contents

<!-- end list -->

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
4.  Now build `docker image build -f luaV2.dockerfile --tag luadev:0.1
    luadevContext`
5.  Use the `docker image inspect ...` to verify the value of the lables
    `maintainer` and `description`
6.  Test the image with `docker container run --rm -it -v
    $PWD/luaCode:/code -e "LUA_VERSION=5.2" --name myLuaDev luadev:0.1`

So you created a custom Docker image for your specific requirements
which you can run whenever you need it.

There are a few things that are not optimal wih this build

1.  It uses the Lua versions supplied in the Alpine package repo, which
    is probably not the one we need
2.  We will need to add some additional Lua libraries to do any useful
    work
3.  Everything is done under the root account

## Activity 14. Images and Docker files on Docker Hub

Browse [Docker Hub](https://hub.docker.com/) were you can find lots of
pre-build images ready for you to use.

You can search for images that have Lua and look at the Dockerfile used
to create the image. For example this
[Dockerfile](https://hub.docker.com/r/abaez/lua/~/dockerfile/) by
[Alejandro Baez](https://github.com/abaez) will build Lua from source,
which is a common pattern when creating images.

## Activity 15. Taking your Docker images to the next level

\#TODO Discuss ARG and ENV.

## Activity 16. Tying it all together with Docker Compose

\#TODO
