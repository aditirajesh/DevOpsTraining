# Docker networking 

1. Contains a networking system to manage communication between containers, the docker host and external networks 
2. Provides isolated flexible networking environments using built-in drivers: bridge, overlay, host and none (driver - network type)
3. when a network isnt created or specified, a default network called bridge is created using a virtual linux bridge called docker0
4. Docker assigns default DNS settings to containers through a built-in DNS server that runs inside the Docker engine itself.
4. Docker automatically generates a virtual /etc/resolv.conf file inside the container with default entries

## Key Concepts:
1. **Network namespaces** – Each Docker container runs inside its own network namespace, isolating its network stack from the host and other containers. This ensures that IP addresses, routing tables, and interfaces don’t conflict across containers.
2. **Virtual Ethernet interfaces (veth pairs)** – Docker uses veth pairs to connect containers to networks. One end is inside the container, and the other connects to a bridge or another network device on the host.
3. **Bridges** – A bridge acts like a virtual switch that forwards traffic between containers and the host. Docker automatically creates a default bridge to connect containers unless specified otherwise.
![screenshot](image.png)
4. **Port mapping** – Containers can expose specific ports to the host using port mapping. This allows external clients to access containerized applications through the host’s IP and a designated port.
5. **DNS Resolution** – Docker provides an internal DNS service that allows containers to resolve each other by name. This makes service discovery easier without needing to hardcode IP addresses.
6. **Subnets and IP addressing** – Docker assigns containers IP addresses from configured subnets. This allows containers to communicate directly with each other within a network.
7. **Routing** – Docker manages routing rules so that packets can move between containers, the host, and external networks. Containers follow the routing table defined by their network namespace.
8. **Firewall rules (iptables)** – Docker configures iptables rules to manage traffic between containers, hosts, and external networks. These rules enforce isolation and port forwarding.

## Networking types:
1. **Bridge** - This is the default for standalone containers. Creates a private internal n/w on the host and containers in the network can communicate with each other using IP addresses/ container names. The containers can connect to the internet via the docker zero network using the NAT masquerade 
2. **Host** - The container shares the network stack of the host itself. Uses the host's IP and network interfaces directly. Good for network performance 
3. **Overlay** - Enables multi-host networking using docker swarm. Creates a distributed network across different nodes, allowing different containers on different hosts to communicate with each other 
4. **None** - Disables networking entirely. 
5. **Macvlan** - containers get assigned a mac address and communicate with each other as though they are physical devices - directly connecting the containers to the physical network. No DHCP for macvlan  
![screenshot](image-1.png)
6. **Ipvlan** - similar to macvlan, uses a different method for traffic handling. More efficient in high-density environments but less flexible. 

## Commands:
### Creating a network 
```
docker network create <network-name>
```

- user defined networks are isolated from the default network. They also have DNS resolution for containers within a network to communicate with each other via the name. This is not present in the default network 

### Listing networks 
```
docker network ls
```
- by default bridge, host and none are created 

### To inspect a network 
```
docker inspect <network-name>
```

### Creating a container in the host network 
```
docker run -it --rm --network host --name <network-name> <image>
```

- it doesn't have a network stack by itself, it shares the host's IP address, port, etc. Therefore, you don't need to expose any ports 

### Specifying driver when creating a network 
```
docker network create -d macvlan \
-- subnet 10.7.1.0/24 \ 
-- gateway 10.7.1.3 \
-o parent=enpos3 \(ipaddress show) #tying the macvlan to the host network interface
<network name>
```

## Task 1: Reverse proxy with docker 
1. Build an nginx container. In the container navigate to the configuration file to set up reverse proxy 
```
docker run -d --name nginx-base -p 80:80 nginx:latest
docker cp nginx-base:/etc/nginx/conf.d/default.conf ~/Desktop/default.conf
```

2. Add a new location for the reverse proxy 
```
location /sample {
    proxy_pass [fulladdress]/;
}
docker cp ~/Desktop/default.conf nginx-base:/etc/nginx/conf.d/
```

3. If the proxy_pass references another container make sure to use the container's upstream 
![screenshot](image-2.png)

4. Containers:
![screenshot](image-3.png)
![screenshot](image-4.png)
![screenshot](image-5.png)

5. This can also be done using a docker compose file to build the flask containers, and the nginx container with the base nginx image with updated configurations 

## Hub and spoke model
1. Create two macvlan networks 
![screenshot](image-10.png)

2. Create and run a container in each network. Make sure to enable NET_ADMIN so adding ip routes will be allowed, and additionally install ip tools in the containers  
![screenshot](image-14.png)

3. Run a router container and connect it to both the networks. Make sure to enable ip forwarding
![screenshot](image-12.png)

4. Add routes on either network to indicate how to reach the other IP via router hop. First obtain the IP addresses of the containers using the docker inspect command 
![screenshot](image-13.png)
![screenshot](image-15.png)

5. Ping the ip address of one container from the other to see if it is working 
![screenshot](image-17.png)
![screenshot](image-16.png)

NET-ADMIN: is used to give capabilities to the container without giving it root privileges 