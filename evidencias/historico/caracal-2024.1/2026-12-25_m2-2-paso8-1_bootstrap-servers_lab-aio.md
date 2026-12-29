(venv-kolla) administrador@lab-aio:~$ kolla-ansible -i ~/all-in-one bootstrap-servers
Bootstrapping servers : ansible-playbook -e @/etc/kolla/globals.yml  -e @/etc/kolla/passwords.yml -e CONFIG_DIR=/etc/kolla --ask-become-pass -e kolla_action=bootstrap-servers /home/administrador/venv-kolla/share/kolla-ansible/ansible/kolla-host.yml  --inventory /home/administrador/all-in-one
BECOME password:
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details

PLAY [Gather facts for all hosts] *******************************************************************************************************************************************************************************

TASK [Group hosts to determine when using --limit] **************************************************************************************************************************************************************
ok: [localhost]

TASK [Gather facts] *********************************************************************************************************************************************************************************************
ok: [localhost]
[WARNING]: Could not match supplied host pattern, ignoring: all_using_limit_True

PLAY [Gather facts for all hosts (if using --limit)] ************************************************************************************************************************************************************
skipping: no hosts matched

PLAY [Apply role baremetal] *************************************************************************************************************************************************************************************

TASK [openstack.kolla.etc_hosts : Include etc-hosts.yml] ********************************************************************************************************************************************************
included: /home/administrador/.ansible/collections/ansible_collections/openstack/kolla/roles/etc_hosts/tasks/etc-hosts.yml for localhost

TASK [openstack.kolla.etc_hosts : Ensure localhost in /etc/hosts] ***********************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.etc_hosts : Ensure hostname does not point to 127.0.1.1 in /etc/hosts] ********************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.etc_hosts : Generate /etc/hosts for all of the nodes] *************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.etc_hosts : Check whether /etc/cloud/cloud.cfg exists] ************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.etc_hosts : Disable cloud-init manage_etc_hosts] ******************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.baremetal : Ensure unprivileged users can use ping] ***************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Set firewall default policy] **************************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.baremetal : Check if firewalld is installed] **********************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Disable firewalld] ************************************************************************************************************************************************************
skipping: [localhost] => (item=firewalld)
skipping: [localhost]

TASK [openstack.kolla.packages : Install packages] **************************************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.packages : Remove packages] ***************************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : include_tasks] *******************************************************************************************************************************************************************
included: /home/administrador/.ansible/collections/ansible_collections/openstack/kolla/roles/docker/tasks/repo-Debian.yml for localhost

TASK [openstack.kolla.docker : Install CA certificates and gnupg packages] **************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Ensure apt sources list directory exists] ****************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Ensure apt keyrings directory exists] ********************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Install docker apt gpg key] ******************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Install docker apt pin] **********************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Ensure old docker repository absent] *********************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Enable docker apt repository] ****************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Update the apt cache] ************************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Check which containers are running] **********************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Check if docker systemd unit exists] *********************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Mask the docker systemd unit on Debian/Ubuntu] ***********************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Install packages] ****************************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Start docker] ********************************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Wait for Docker to start] ********************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Ensure containers are running after Docker upgrade] ******************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Ensure docker config directory exists] *******************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Write docker config] *************************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Remove old docker options file] **************************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker : Ensure docker service directory exists] ******************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Configure docker service] ********************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Ensure the path for CA file for private registry exists] *************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Ensure the CA file for private registry exists] **********************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker : Flush handlers] ******************************************************************************************************************************************************************

RUNNING HANDLER [openstack.kolla.docker : Restart docker] *******************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : Start and enable docker] *********************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker : include_tasks] *******************************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.kolla_user : Ensure groups are present] ***************************************************************************************************************************************************
skipping: [localhost] => (item=docker)
skipping: [localhost] => (item=sudo)
skipping: [localhost] => (item=kolla)
skipping: [localhost]

TASK [openstack.kolla.kolla_user : Create kolla user] ***********************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.kolla_user : Add public key to kolla user authorized keys] ********************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.kolla_user : Grant kolla user passwordless sudo] ******************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker_sdk : Get Python] ******************************************************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker_sdk : Check if Python environment is externally managed] ***************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker_sdk : Set docker_sdk_python_externally_managed fact] *******************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.docker_sdk : Install packages] ************************************************************************************************************************************************************
changed: [localhost]

TASK [openstack.kolla.docker_sdk : Check if packaging is already installed] *************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker_sdk : Install packaging into virtualenv] *******************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker_sdk : Install latest pip in the virtualenv] ****************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.docker_sdk : Install docker SDK for python using pip] *************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Ensure node_config_directory directory exists] ********************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.apparmor_libvirt : include_tasks] *********************************************************************************************************************************************************
included: /home/administrador/.ansible/collections/ansible_collections/openstack/kolla/roles/apparmor_libvirt/tasks/remove-profile.yml for localhost

TASK [openstack.kolla.apparmor_libvirt : Get stat of libvirtd apparmor profile] *********************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.apparmor_libvirt : Get stat of libvirtd apparmor disable profile] *************************************************************************************************************************
ok: [localhost]

TASK [openstack.kolla.apparmor_libvirt : Remove apparmor profile for libvirt] ***********************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Change state of selinux] ******************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Set https proxy for git] ******************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Set http proxy for git] *******************************************************************************************************************************************************
skipping: [localhost]

TASK [openstack.kolla.baremetal : Configure ceph for zun] *******************************************************************************************************************************************************
skipping: [localhost]

PLAY RECAP ******************************************************************************************************************************************************************************************************
localhost                  : ok=36   changed=12   unreachable=0    failed=0    skipped=25   rescued=0    ignored=0