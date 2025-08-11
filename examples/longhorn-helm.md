# Longhorn with helm

## Add the Longhorn Helm repository:

helm repo add longhorn https://charts.longhorn.io

## Fetch the latest charts from the repository:

helm repo update

## Install Longhorn in the longhorn-system namespace. To install Longhorn with Helm 2, use this command:

helm install longhorn/longhorn --name longhorn --namespace longhorn-system

## To install Longhorn with Helm 3, use these commands:

kubectl create namespace longhorn-system
helm install longhorn longhorn/longhorn --namespace longhorn-system

## To confirm that the deployment succeeded, run:

kubectl -n longhorn-system get pod

## REFERENCE

- https://longhorn.io/docs/1.1.2/deploy/install/install-with-helm/
