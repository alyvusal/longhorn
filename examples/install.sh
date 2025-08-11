# https://longhorn.io/docs/1.1.2/advanced-resources/deploy/customizing-default-settings/
on infra installed with helm,
on prod installed with kubectl

# on worker nodes
yum -y install iscsi-initiator-utils
systemctl -q enable iscsid
systemctl start iscsid
yum -y install nfs-utils
# We also provide an iscsi installer to make it easier for users to install open-iscsi automatically
kubectl create namespace longhorn-system
kubectl -n longhorn-system apply -f https://raw.githubusercontent.com/longhorn/longhorn/v1.2.3/deploy/prerequisite/longhorn-iscsi-installation.yaml
kubectl -n longhorn-system apply -f https://raw.githubusercontent.com/longhorn/longhorn/v1.2.3/deploy/prerequisite/longhorn-nfs-installation.yaml


# apply
helm repo add longhorn https://charts.longhorn.io
helm repo update
helm install longhorn longhorn/longhorn --namespace longhorn-system -f helm-values.yaml --version 1.2.3 \
  -f helm-values-ingress.yaml
# or
helm install longhorn longhorn/longhorn \
  --namespace longhorn-system \
  --set defaultSettings.defaultDataLocality=best-effort \
  --set concurrentAutomaticEngineUpgradePerNodeLimit=1 \
  --version 1.2.4

kubectl patch storageclass longhorn -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
kubectl -n longhorn-system get pod
# deploy with deployment manifest
https://raw.githubusercontent.com/longhorn/longhorn/v1.2.2/deploy/longhorn.yaml

# upgrade
helm upgrade longhorn longhorn/longhorn \
  --namespace longhorn-system \
  --set defaultSettings.defaultDataLocality=best-effort \
  --set concurrentAutomaticEngineUpgradePerNodeLimit=1 \
  --atomic \
  --kube-context infrakubecls01.cloudlinux.com \
  --version 1.2.4

# basic auth
USER=admin ; PASSWORD='ark9kKhL>#.q'
echo "${USER}:$(openssl passwd -stdin -apr1 <<< ${PASSWORD})" >> auth
kubectl -n longhorn-system create secret generic basic-auth --from-file=auth
kubectl apply -f ingress.yml

# error for v1.2.0
https://github.com/longhorn/longhorn/issues/2964#issuecomment-910969543

Workaround: manually add a new flag --default-fstype=ext4 to the csi-provisioner deployment in longhorn-system namespace. It should look like this:

```yaml
      containers:
      - args:
        - --v=2
        - --csi-address=$(ADDRESS)
        - --timeout=1m50s
        - --leader-election
        - --leader-election-namespace=$(POD_NAMESPACE)
        - --default-fstype=ext4
        env:
```
Root cause:

The field fsType is missing in the PV created in Longhorn v1.2.0. And this prevents Kubernetes from changing the volume ownership and permissions, link
The problem of missing fsType in PVs seems to come from the csi-provisioner. In the old csi-provisioner (v1.6.0), the defaultFSType is hard-coded to ext4, link.  However, in the new csi-provisioner (v2.1.2) it is empty by default, link.

# backup store
https://github.com/longhorn/longhorn/tree/v1.2.2/deploy/backupstores
