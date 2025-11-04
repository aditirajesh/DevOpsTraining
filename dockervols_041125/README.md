# Docker Volumes 

1. Docker containers -> good with stateless applications (state destroyed when the container is stopped or terminated)

2. For persistent storage -> volumes are used. The volumes are attached to the container and are managed by docker. 

3. They exist independent of the container and can be reattached to different containers after failure. 

4. Stored at: /var/lib/docker/volumes

5. Volumes are mounted to filesystem paths in your containers. When containers write to a path beneath a volume mount point, the changes will be applied to the volume instead of the container’s writable image layer. The written data will still be available if the container stops – as the volume’s stored separately on your host, it can be remounted to another container or accessed directly using manual tools.

6. Bind mounts - This directly points to a path on your host file system /home/user/data. These are tightly coupled to a host's machine path. These bind mounts are managed by the user directly. 

7. Volumes : better for providing permanent storage to operational containers. Bind Mounts: comvenient for dev workflows -> eg to test changes 

8. Volumes use cases: DB Storage, App data, caches, data backups, sharing data between containers, write to remote filesystems 

## Commands 

1. Running a volume 
```
docker run -it -v demo_volume:/data ubuntu:22.04 
```

- it attaches the terminal to the volume. Name of the vol: demo_volume and path: /data

2. Reattaching same volume to a different container 
```
docker run -it -v demo_volume:/app alpine:latest
```
- volume will be reused. files created when attached to the first container will still persist. 

3. Creating a volume manually:
```
docker volume create app_data
```

4. Reusing volumes 
```
# Create the first container
$ docker run -d --name db -v app_data:/data database-image:latest

# Create the second container
$ docker run -d --name backup --volumes-from db backup-image:latest
```

5. Can define volume mountpoints in the dockerfile. The -v flag overrides the dockerfile content 
```
FROM ubuntu:22.04
VOLUME /app_data
```

6. Listing all volumes:
```
docker volume ls
```

7. Detailed information about a volume:
```
docker volume inspect demo_volume
```

8. Delete volume:
```
docker volume rm demo_volume
```

9. Clean up unused volumes:
```
docker volume prune
```

## Docker volume permissions 
1. Bind mounts: a] permissions are directly inherited from the host system 
b] UID/GID of the user running the process in the container must match the permissions of the UID/GID of the owner of the files on the host 

2. Named volumes: managed by docker and are often given root permissions 

3. Read-Only volumes: prevents container from modifying the data within a volume (:ro flag)
```
/host/path:/container/path:ro or --mount type=volume,source=myvolume,target=/container/path,readonly
```

## Task 1: Shared volume

### Creating the shared volume:
![screenshot](image-2.png)

### Attaching volume to two containers, one write, other read only
![screenshot](image-3.png)

### Writing into the volume
![screenshot](image.png)

### Reading file from the read-only container
![screenshot](image-1.png)

# Docker Layers 
1. Container images are composed of layers. Each of these layers once created are immutable 
- The first layer adds basic commands and a package manager, such as apt.
- The second layer installs a Python runtime and pip for dependency management.
- The third layer copies in an application’s specific requirements.txt file.
- The fourth layer installs that application’s specific dependencies.
- The fifth layer copies in the actual source code of the application.
![screenshot](image-4.png)

2. Allows layers to be reused between images. This makes builds faster and reduces the amount of storage and bw required to distribute the images. 
![screenshot](image-5.png)

## Stacking of layers:
1. After each layer is downloaded, it is extracted into its own directory on the host filesystem.
2. When you run a container from an image, a union filesystem is created where layers are stacked on top of each other, creating a new and unified view.
3. When the container starts, its root directory is set to the location of this unified directory, using chroot.

- to save changes as a new image layer, the docker commit command is used
```
docker container commit -m "Add node" base-container node-base
```

- to view layers of your image:
```
docker image history node-base
```

## Task 2: Using docker-compose

### Create a shared network for the two containers to interact
![screenshot](image-6.png)

### Create docker compose file 
- one container for mysql - with credentials present in /secrets
- another container for apache, depends on mysql 
- both containers have to be under the same network 
- create dockerignore file to add unwanted files 
- php file (web page). Make sure to use a bind mount for the apache container 

### Run docker compose and check the site 
![screenshot](image-7.png)
![screenshot](image-8.png)

## Task 2: Using docker swarm 

### Create an overlay network 
![screenshot](image-6.png)
- in the stack.yml file mention that the network is overlay 

### Build php image from the docker file 
![screenshot](image-9.png)

### Initialise docker swarm 
![screenshot](image-10.png)

### Create two secrets using "docker secret" - one for the user and the other for the password 
![screenshot](image-11.png)

### Create a stack.yml file with two services - one for db and the other for web
 - deploy stack 
 ![screenshot](image-12.png)

### Check if the services are running and check the site
![screenshot](image-13.png)
![screenshot](image-14.png)
