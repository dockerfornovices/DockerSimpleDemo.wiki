
Table of Contents
=================

   * [Docker Workbook](#docker-workbook)
   * [Introduction](#introduction)
   * [Basic operations](#basic-operations)
      * [Activity 1. Pull an image from the Docker Hub registry](#activity-1-pull-an-image-from-the-docker-hub-registry)
      * [Activity 2. What’s in a Docker image?](#activity-2-whats-in-a-docker-image)
      * [Activity 3. Run a container pulled from Docker Hub](#activity-3-run-a-container-pulled-from-docker-hub)
         * [Activity 3.1. Run an image not pulled into the local cache?](#activity-31-run-an-image-not-pulled-into-the-local-cache)
      * [Activity 4. Start a container and look inside](#activity-4-start-a-container-and-look-inside)
      * [Activity 5. Reading container logs](#activity-5-reading-container-logs)
   * [Container lifecycle](#container-lifecycle)
      * [Activity 6. State is run](#activity-6-state-is-run)
      * [Activity 7. State is exited](#activity-7-state-is-exited)
      * [Activity 8. Remove the container](#activity-8-remove-the-container)
   * [Containers communicating with the outside world](#containers-communicating-with-the-outside-world)
      * [Activity 9. Publishing Network Ports](#activity-9-publishing-network-ports)
      * [Activity 10. Using Bind Mounts to preserve file system changes](#activity-10-using-bind-mounts-to-preserve-file-system-changes)
   * [Build this image with “docker image build -f luaV2.dockerfile –tag luadev .”](#build-this-image-with-docker-image-build--f-luav2dockerfile-tag-luadev-)
   * [then run with “docker container run –rm -it –name myLuadev luadev”](#then-run-with-docker-container-run-rm--it-name-myluadev-luadev)
      * [Activity 12. Images and Docker files on Docker Hub](#activity-12-images-and-docker-files-on-docker-hub)
      * [Activity 13. Taking your Docker images to the next level](#activity-13-taking-your-docker-images-to-the-next-level)
      * [Activity 14. Tying it all together with Docker Compose](#activity-14-tying-it-all-together-with-docker-compose)

Created by [gh-md-toc](https://github.com/ekalinin/github-markdown-toc)
