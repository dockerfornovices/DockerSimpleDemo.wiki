m4_changequote([, ])m4_dnl
m4_define([m4_counter],[0])m4_dnl
m4_define([m4_ExNumber],[m4_define([m4_counter],m4_eval(m4_counter+1))Activity m4_counter])m4_dnl
m4_define([m4_ExNumberNoBump], Activity [m4_counter])m4_dnl
[#] Docker Simple Demo Workbook

You can find up to date versions of this workbook and supporting material
at https://github.com/alecthegeek/DockerSimpleDemo

A copy of this workbook is also available on Google Drive.
Feel free to make a copy and add your own notes.

https://docs.google.com/document/d/1jY1Ve2zL0boCcBAWNrt8wN0nusc7jwg5afwg9lka2Ng/edit?usp=sharing


[##] Introduction

You should have a working Docker environment.
Follow the instructions in the [[[SetUp]]] section.


__NOTE__: These examples do not document all the options and the explanations are not exhaustive.
You should have the Docker documentation handy as you try to understand the what is happening.
For example https://docs.docker.com/engine/reference/commandline/container/ and 
https://docs.docker.com/engine/reference/commandline/image/

All these examples use the Docker command line interface and you will need to open a terminal
with access to the `docker` command.

This workbook is written for the people who are attending the related "Docker for Novices" workshop.
It can also be used as a standalone resource.

[##] m4_ExNumber. Pulling an image from the Docker Hub registry

* `docker image pull alpine:latest`

This will download the official image for Alpine Linux from Docker Hub, specifically the version tagged with the string "latest".

Notes:

* [[Docker Hub]](https://hub.docker.com/) is a public registry of many, many, images you can download and use.

* It's an anti pattern not supply the image tag.
It is an optional field, and wil default to `latest`, but you should always supply an explicit tag.

* The tag `latest` is not guaranteed to be the latest version. It's just the default tag,
and by convention is should be the latest production version of a container image.

[##] m4_ExNumber. Running the image we pulled from Hub

* `docker run -it --name myAlpine alpine`  (then type exit to return to the workstation prompt)

The `-it` options connects the container to your terminal session.
Refer to the
[[documentation]](https://docs.docker.com/v17.09/edge/engine/reference/commandline/container_run/#options)
for more details

[###] m4_ExNumberNoBump.1. Bonus: What happens when we run an image we have not pulled into out local cache?

* Delete the image we downloaded `docker image rm -f alpine`
* Now try and run the image again `docker run -it --name myAlpine alpine`

If the image is not in our local cache then it will get automatically downloaded,
in simple development environments we don't often use `docker image pull ...`

[##] m4_ExNumber. What's in a Docker image?

* `docker image inspect alpine|less`

Lots of information, so it can be confusing, but look for the values for `Cmd` and `Env` metadata .

(In case you forgot the search command in `less` is the `\` character)

Note: Passing value via the Environment is one of the ways we pass config information
into a container at startup.

Some handy versions of the inspect command

* `docker image inspect alpine --format '{{.ContainerConfig.Cmd}}'`
* `docker image inspect alpine --format '{{.ContainerConfig.Env}}'`

[##] m4_ExNumber. Let's start a container and look inside

* Make sure the container does not exist with ``
* Run the a container in daemon mode `docker container run -d --name myAlpine alpine`
* What is the state of our running container? `docker container ls`. Oops -- no container!
* Try the `-a` (all) flag, as follows `docker container ls -a`. Our container exited as soon as it started because it started in daemon mode and bash exited with no terminal input
* Let's connect to the same container with `docker container attach myAlpine`
* Now let's inspect the running container with `docker container inspect myAlpine|less`

It's tedious to keep typing `docker container ...` and `docker image ...`. Let's create some aliases to make life easier

* `alias doci="docker image"`
* `alias docc="docker container"`

The rest of these examples assume you have created these aliases.

[##] m4_ExNumber. Reading container logs

* Tidy up from last exercise `docc rm -f myApline`
* Start an image

`docc run -d --name myAlpine alpine /bin/sh -c 'while echo $(( i += 1)) ; do sleep 5 ; done'`

This container will keep going "forever", printing out integers every five seconds to the container standard out (stdout).
We can see the log ouput with the `docker container logs` command, .e.g.

* `docc logs --follow myAlpine`

NOTE: Docker expects containers to write log messages to stdout or stderr. It's common pattern for the last command in a process startup script (started by the CMD or ENTRYPOINT entries) is to tail the application log to stdout after starting the main container process.

[##] m4_ExNumber. So what is the lifecycle of a container?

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
* Now `ls -a` and `inspect` show the container really has gone. __This includes any changes the container made to the file system__, because container file systems are not persistant.

TIP: One we are happy we don't need to access to the container after it's stopped we can pass the `--rm` option to `docc run ...`.

* `docc run -d --rm --name myAlpine alpine`

Thwe container has no command to run so it should exit emmeduielyt and the container removed. You can verify this with the `inspect` and `ls -a` commands

TIP: After stopping a container with `docc stop ...` you can use `docc start ...` to make it active again.


[##] m4_ExNumber. Building Images and Passing environment values to our container

There are lots and lots of Docker images around the Internet. But sometimes you need something
different. Let's build an image

Suppose we want a small Lua development environment. We can create one by building
our own image

1. Create a dockerfile, you could use the default name (`Dockerfile`), but I'll use the name `lua.dockerfile`
(using the `.dockerfile` suffix convention is always recommended) with the following contents
```
FROM alpine:latest

# Build this image with "docker image build -f lua.dockerfile  --tag luadev <context>"
# then run with "docker container run --rm -it --name myLuadev luadev"

# Add some meta data -- these are expected minimum
LABEL maintainer  "Alec Clews <alecclews@gmail.com>"
LABEL description "Linux with Lua"

# Add content to the base Alpine image
RUN apk add --no-cache lua

# Add a default startup command
CMD ["/bin/sh"]
```

2. Create a new empty directory that contains **only** the files needed to build your container e.e. `mkdir luadevContext`
3. This example is so simple that no additional content is required to the context stays empty
4. Now build docker image build -f lua.dockerfile  --tag luadev luadevContext`
5. Use the `docker image inspect ...` to verify the value of the lables `maintainer` and `description`
6. Test the image with `docker container run --rm -it --name myLuadev luadev lua -v`


So you created a custom Docker image for your specific requirements which you can run whenever you need it.

There are a few things that are not optimal wih this build

1. It uses the Lua version supplied in the Alpine package repo, which is probably not the one we need
2. We will need to add some additional Lua libraries to do any useful work
3. Everything is done under the root account

We'll look at fixing some of these issues later.

[##] m4_ExNumber. Images and Docker files on Docker Hub

Browse [[Docker Hub]](https://hub.docker.com/) were you can find lots of pre-build images ready for you to use.

You can search for images that have Lua and look at the Dockerfile used to create the image.
For example this [[Dockerfile]](https://hub.docker.com/r/abaez/lua/~/dockerfile/)
by [[Alejandro Baez]](https://github.com/abaez) will build Lua
from source, which is a common pattern when creating images.

[##] m4_ExNumber. Using Bind Mounts to preserve file system changes

So let's create a slightly more useful Lua development environment and start coding.

1. Start with more sophisticated Docker file
```
FROM alpine:latest

LABEL maintainer  "Alec Clews <alecclews@gmail.com>"
LABEL description "Linux with Lua"


ENV LUA_MAJOR_VERSION 5.1
ENV LUA_MINOR_VERSION 5
ENV LUA_VERSION ${LUA_MAJOR_VERSION}.${LUA_MINOR_VERSION}

[#] Dependencies
RUN apk add --update make tar unzip gcc openssl-dev readline-dev curl libc-dev  ncurses-dev


RUN curl -L http://www.lua.org/ftp/lua-${LUA_VERSION}.tar.gz | tar xzf -
WORKDIR /lua-$LUA_VERSION

RUN (echo password; echo password) | adduser -h code developer

USER developer

WORKDIR /code

CMD ["/bin/sh"]
```
2.  On your work station operating system create a development directory, e.f. `mkdir myCode`
3. Copy some Lua code into your new directory
4. Start your development container with the `-v` paramater
```
docker container run --rm -it -v $PWD/myCode:/code --name myLuadev luadev2
```

[#] m4_ExNumber. Network Port Mapping

During this workshop we don't have time to cover Docker networking, but
it's important to have a basic understanding on how to use port mapping.

The idea is that we can access a network service in our container by exposing
the correct IP port on the Docker container. An example should help make this clear

I've created a simple Docker image that runs a Go API server.

(Side Note: the Dockefile for this shows how to use the Builder pattern
to substantially reduce the final image)

The API server responds to API calls on port 80. So normally we could
get an intresting result by running the API server on our local
workstation and then running and HTML get on the correct URL. For example

Pull and run the container as follows

`docker container run -p 8089:8000 --rm -d alecthegeek/api-server:latest`

The server code on the container exposes the API on port 8000.

The `-p` option maps the container port to port 8089 on the host interfaces (IP address 0.0.0.0)

Test with by running curl or your browser against the url `http://0.0.0.0:8089/people`.
For exmaple with curl

```
curl -v http://0.0.0.0:8089/people
```

You can also test the API with a browser on the same URL.



#TODO
