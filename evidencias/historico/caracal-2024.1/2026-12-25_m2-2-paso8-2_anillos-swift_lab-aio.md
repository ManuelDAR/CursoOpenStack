(venv-kolla) administrador@lab-aio:~$ sudo docker pull docker.io/kolla/swift-base:2024.1-ubuntu-jammy
Error response from daemon: pull access denied for kolla/swift-base, repository does not exist or may require 'docker login'
(venv-kolla) administrador@lab-aio:~$ echo "========== DOCKER HUB: REPOSITORIO =========="
curl -sS -o /tmp/swift-repo.json -w 'HTTP %{http_code}\n' \
  https://hub.docker.com/v2/repositories/kolla/swift-base/

python3 -m json.tool /tmp/swift-repo.json 2>/dev/null | head -35

echo
echo "========== DOCKER HUB: AUTENTICACIÓN ANÓNIMA =========="

TOKEN=$(curl -fsSL \
  'https://auth.docker.io/token?service=registry.docker.io&scope=repository:kolla/swift-base:pull' \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["token"])')

echo
echo "========== REGISTRY V2: MANIFEST =========="

curl -sS -o /dev/null -w 'HTTP %{http_code}\n' \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.docker.distribution.manifest.v2+json' \
  https://registry-1.docker.io/v2/kolla/swift-base/manifests/2024.1-ubuntu-jammy

rm -f /tmp/swift-repo.json
unset TOKEN
========== DOCKER HUB: REPOSITORIO ==========
HTTP 404
{
    "message": "httperror 404: object not found",
    "errinfo": {
        "namespace": "kolla",
        "repository": "swift-base"
    }
}

========== DOCKER HUB: AUTENTICACIÓN ANÓNIMA ==========

========== REGISTRY V2: MANIFEST ==========
HTTP 401
(venv-kolla) administrador@lab-aio:~$ echo "========== KOLLA-ANSIBLE =========="
kolla-ansible --version

echo
echo "========== KOLLA-BUILD =========="
command -v kolla-build || echo "kolla-build no encontrado"

echo
echo "========== PAQUETES PYTHON =========="
pip show kolla
pip show kolla-ansible

echo
echo "========== DOCKER =========="
sudo docker version --format '{{.Server.Version}}'

echo
echo "========== ESPACIO DISPONIBLE =========="
df -h /
docker system df
========== KOLLA-ANSIBLE ==========
18.8.1

========== KOLLA-BUILD ==========
kolla-build no encontrado

========== PAQUETES PYTHON ==========
WARNING: Package(s) not found: kolla
Name: kolla-ansible
Version: 18.8.1.dev21
Summary: Ansible Deployment of Kolla containers
Home-page: https://docs.openstack.org/kolla-ansible/latest/
Author: OpenStack
Author-email: openstack-discuss@lists.openstack.org
License: Apache License, Version 2.0
Location: /home/administrador/venv-kolla/lib/python3.12/site-packages
Requires: bcrypt, cryptography, hvac, Jinja2, jmespath, oslo.config, oslo.utils, passlib, pbr, PyYAML
Required-by:

========== DOCKER ==========
29.10.2

========== ESPACIO DISPONIBLE ==========
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        61G  3.2G   58G   6% /
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
(venv-kolla) administrador@lab-aio:~$ echo "========== PAQUETE SWIFT =========="
apt-cache policy swift swift-object swift-proxy

echo
echo "========== BUSCAR SWIFT-RING-BUILDER =========="
apt-cache search swift | grep -Ei 'swift|object.storage'

echo
echo "========== COMPROBAR EJECUTABLE =========="
command -v swift-ring-builder || true
========== PAQUETE SWIFT ==========
swift:
  Installed: (none)
  Candidate: 2.33.0-0ubuntu1.2
  Version table:
     2.33.0-0ubuntu1.2 500
        500 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu noble-security/main amd64 Packages
     2.33.0-0ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu noble/main amd64 Packages
swift-object:
  Installed: (none)
  Candidate: 2.33.0-0ubuntu1.2
  Version table:
     2.33.0-0ubuntu1.2 500
        500 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu noble-security/main amd64 Packages
     2.33.0-0ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu noble/main amd64 Packages
swift-proxy:
  Installed: (none)
  Candidate: 2.33.0-0ubuntu1.2
  Version table:
     2.33.0-0ubuntu1.2 500
        500 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu noble-security/main amd64 Packages
     2.33.0-0ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu noble/main amd64 Packages

========== BUSCAR SWIFT-RING-BUILDER ==========
python-swiftclient-doc - Client library for Openstack Swift API - doc
python3-swift - distributed virtual object store - Python 3 libraries
python3-swiftclient - Client library for Openstack Swift API - Python 3.x
swift - distributed virtual object store - common files
swift-account - distributed virtual object store - account server
swift-container - distributed virtual object store - container server
swift-doc - distributed virtual object store - documentation
swift-object - distributed virtual object store - object server
swift-object-expirer - distributed virtual object store - object expirer
swift-proxy - distributed virtual object store - proxy server
golang-github-ncw-swift-dev - Go language interface to Swift / Openstack / Rackspace cloud files
golang-github-ncw-swift-v2-dev - Go language interface to Swift
librust-bitter-dev - Swiftly extracts unaligned bit-level data from a byte slice - Rust source code
php-swiftmailer - Swiftmailer, free feature-rich PHP mailer
puppet-module-swift - Puppet module for OpenStack Swift
python3-backup2swift - backup data to OpenStack Swift - python 3.x
python3-swiftsc - simple client library of OpenStack Swift for python3
swift-bench - benchmarking tool for Swift
swift-tools - Swift cluster cli helpers utilities

========== COMPROBAR EJECUTABLE ==========
(venv-kolla) administrador@lab-aio:~$ cd /tmp

apt-get download python3-swift

echo
echo "========== CONTENIDO DEL PAQUETE =========="

DEB=$(find /tmp -maxdepth 1 -name 'python3-swift_*.deb' -print -quit)

dpkg-deb -c "$DEB" | grep -E 'swift-ring-builder|ringbuilder|/swift/'

echo
echo "========== DEPENDENCIAS =========="

dpkg-deb -f "$DEB" Depends
Get:1 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 python3-swift all 2.33.0-0ubuntu1.2 [649 kB]
Fetched 649 kB in 1s (435 kB/s)

========== CONTENIDO DEL PAQUETE ==========
drwxr-xr-x root/root         0 2026-12-04 23:56 ./etc/swift/
-rw-r--r-- root/root       205 2026-12-04 23:56 ./etc/swift/account-server.conf
-rw-r--r-- root/root       236 2026-12-04 23:56 ./etc/swift/container-server.conf
-rw-r--r-- root/root       284 2026-12-04 23:56 ./etc/swift/object-expirer.conf
-rw-r--r-- root/root       200 2026-12-04 23:56 ./etc/swift/object-server.conf
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/
-rw-r--r-- root/root      3841 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/__init__.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/account/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/__init__.py
-rw-r--r-- root/root      1726 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/auditor.py
-rw-r--r-- root/root     24580 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/backend.py
-rw-r--r-- root/root     24843 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/reaper.py
-rw-r--r-- root/root       850 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/replicator.py
-rw-r--r-- root/root     14715 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/server.py
-rw-r--r-- root/root      4201 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/account/utils.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/cli/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/__init__.py
-rw-r--r-- root/root      7279 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/container_deleter.py
-rw-r--r-- root/root     17724 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/dispersion_report.py
-rw-r--r-- root/root      5558 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/form_signature.py
-rw-r--r-- root/root     27268 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/info.py
-rw-r--r-- root/root     49199 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/manage_shard_ranges.py
-rw-r--r-- root/root     55257 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/recon.py
-rw-r--r-- root/root      2811 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/recon_cron.py
-rw-r--r-- root/root     36235 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/relinker.py
-rw-r--r-- root/root      5074 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/reload.py
-rw-r--r-- root/root     11977 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/ring_builder_analyzer.py
-rw-r--r-- root/root     63589 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/ringbuilder.py
-rw-r--r-- root/root      6553 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/ringcomposer.py
-rw-r--r-- root/root      7462 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/cli/shard-info.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/
-rw-r--r-- root/root        35 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/__init__.py
-rw-r--r-- root/root      2549 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/base_storage_server.py
-rw-r--r-- root/root     12923 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/bufferedhttp.py
-rw-r--r-- root/root     17419 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/constraints.py
-rw-r--r-- root/root      6466 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/container_sync_realms.py
-rw-r--r-- root/root     12279 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/daemon.py
-rw-r--r-- root/root     45223 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/db.py
-rw-r--r-- root/root      6706 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/db_auditor.py
-rw-r--r-- root/root     45822 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/db_replicator.py
-rw-r--r-- root/root      5564 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/digest.py
-rw-r--r-- root/root     29707 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/direct_client.py
-rw-r--r-- root/root      3466 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/error_limiter.py
-rw-r--r-- root/root      5855 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/exceptions.py
-rw-r--r-- root/root      2466 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/header_key_dict.py
-rw-r--r-- root/root      4623 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/http.py
-rw-r--r-- root/root     17165 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/http_protocol.py
-rw-r--r-- root/root     41295 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/internal_client.py
-rw-r--r-- root/root      2389 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/linkat.py
-rw-r--r-- root/root     32357 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/manager.py
-rw-r--r-- root/root     31958 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/memcached.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/
-rw-r--r-- root/root      1503 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/__init__.py
-rw-r--r-- root/root      8179 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/account_quotas.py
-rw-r--r-- root/root     11619 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/acl.py
-rw-r--r-- root/root      3301 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/backend_ratelimit.py
-rw-r--r-- root/root     35716 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/bulk.py
-rw-r--r-- root/root      5895 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/catch_errors.py
-rw-r--r-- root/root      8643 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/cname_lookup.py
-rw-r--r-- root/root      5444 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/container_quotas.py
-rw-r--r-- root/root      7596 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/container_sync.py
-rw-r--r-- root/root     19602 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/copy.py
-rw-r--r-- root/root      3813 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crossdomain.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/
-rw-r--r-- root/root      1498 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/__init__.py
-rw-r--r-- root/root     11446 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/crypto_utils.py
-rw-r--r-- root/root     20452 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/decrypter.py
-rw-r--r-- root/root     17084 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/encrypter.py
-rw-r--r-- root/root     17436 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/keymaster.py
-rw-r--r-- root/root      7128 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/kmip_keymaster.py
-rw-r--r-- root/root      5054 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/crypto/kms_keymaster.py
-rw-r--r-- root/root     20396 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/dlo.py
-rw-r--r-- root/root      8750 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/domain_remap.py
-rw-r--r-- root/root      4925 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/etag_quoter.py
-rw-r--r-- root/root     20161 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/formpost.py
-rw-r--r-- root/root      5997 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/gatekeeper.py
-rw-r--r-- root/root      2075 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/healthcheck.py
-rw-r--r-- root/root     26901 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/keystoneauth.py
-rw-r--r-- root/root     10060 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/list_endpoints.py
-rw-r--r-- root/root     10610 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/listing_formats.py
-rw-r--r-- root/root      1308 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/memcache.py
-rw-r--r-- root/root      5366 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/name_check.py
-rw-r--r-- root/root     22638 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/proxy_logging.py
-rw-r--r-- root/root     14295 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/ratelimit.py
-rw-r--r-- root/root      4559 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/read_only.py
-rw-r--r-- root/root     18164 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/recon.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/__init__.py
-rw-r--r-- root/root     16745 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/acl_handlers.py
-rw-r--r-- root/root      3902 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/acl_utils.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/
-rw-r--r-- root/root      2175 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/__init__.py
-rw-r--r-- root/root      4914 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/acl.py
-rw-r--r-- root/root      2947 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/base.py
-rw-r--r-- root/root     17706 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/bucket.py
-rw-r--r-- root/root      1410 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/location.py
-rw-r--r-- root/root      1679 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/logging.py
-rw-r--r-- root/root      7497 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/multi_delete.py
-rw-r--r-- root/root     36519 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/multi_upload.py
-rw-r--r-- root/root      9310 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/obj.py
-rw-r--r-- root/root      1469 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/object_lock.py
-rw-r--r-- root/root      2097 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/s3_acl.py
-rw-r--r-- root/root      2526 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/service.py
-rw-r--r-- root/root      1701 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/tagging.py
-rw-r--r-- root/root      2703 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/controllers/versioning.py
-rw-r--r-- root/root      4800 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/etree.py
-rw-r--r-- root/root       857 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/exception.py
-rw-r--r-- root/root     19573 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/s3api.py
-rw-r--r-- root/root     66272 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/s3request.py
-rw-r--r-- root/root     25504 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/s3response.py
-rw-r--r-- root/root     18383 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/s3token.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/
-rw-r--r-- root/root       443 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/access_control_policy.rng
-rw-r--r-- root/root       780 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/bucket_logging_status.rng
-rw-r--r-- root/root      2009 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/common.rng
-rw-r--r-- root/root       568 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/complete_multipart_upload.rng
-rw-r--r-- root/root       557 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/complete_multipart_upload_result.rng
-rw-r--r-- root/root       399 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/copy_object_result.rng
-rw-r--r-- root/root       397 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/copy_part_result.rng
-rw-r--r-- root/root       321 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/create_bucket_configuration.rng
-rw-r--r-- root/root       801 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/delete.rng
-rw-r--r-- root/root      1412 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/delete_result.rng
-rw-r--r-- root/root       732 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/error.rng
-rw-r--r-- root/root       482 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/initiate_multipart_upload_result.rng
-rw-r--r-- root/root      1555 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/lifecycle_configuration.rng
-rw-r--r-- root/root       700 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/list_all_my_buckets_result.rng
-rw-r--r-- root/root      2562 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/list_bucket_result.rng
-rw-r--r-- root/root      2059 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/list_multipart_uploads_result.rng
-rw-r--r-- root/root      1657 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/list_parts_result.rng
-rw-r--r-- root/root      3005 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/list_versions_result.rng
-rw-r--r-- root/root       269 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/location_constraint.rng
-rw-r--r-- root/root       652 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/schema/versioning_configuration.rng
-rw-r--r-- root/root     18381 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/subresource.py
-rw-r--r-- root/root      6575 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/s3api/utils.py
-rw-r--r-- root/root     80194 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/slo.py
-rw-r--r-- root/root     26185 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/staticweb.py
-rw-r--r-- root/root     35236 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/symlink.py
-rw-r--r-- root/root     38318 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/tempauth.py
-rw-r--r-- root/root     36740 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/tempurl.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/versioned_writes/
-rw-r--r-- root/root      2118 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/versioned_writes/__init__.py
-rw-r--r-- root/root     38701 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/versioned_writes/legacy.py
-rw-r--r-- root/root     66014 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/versioned_writes/object_versioning.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/middleware/x_profile/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/x_profile/__init__.py
-rw-r--r-- root/root      1057 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/x_profile/exceptions.py
-rw-r--r-- root/root     21405 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/x_profile/html_viewer.py
-rw-r--r-- root/root     10237 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/x_profile/profile_model.py
-rw-r--r-- root/root      9918 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/middleware/xprofile.py
-rw-r--r-- root/root      1109 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/recon.py
-rw-r--r-- root/root      5350 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/registry.py
-rw-r--r-- root/root     37521 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/request_helpers.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/ring/
-rw-r--r-- root/root       758 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/ring/__init__.py
-rw-r--r-- root/root     81478 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/ring/builder.py
-rw-r--r-- root/root     31543 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/ring/composite_builder.py
-rw-r--r-- root/root     24275 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/ring/ring.py
-rw-r--r-- root/root     26083 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/ring/utils.py
-rw-r--r-- root/root      5423 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/splice.py
-rw-r--r-- root/root     37407 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/storage_policy.py
-rw-r--r-- root/root     62130 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/swob.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/common/utils/
-rw-r--r-- root/root    232885 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/utils/__init__.py
-rw-r--r-- root/root      8550 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/utils/ipaddrs.py
-rw-r--r-- root/root     12084 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/utils/libc.py
-rw-r--r-- root/root     15392 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/utils/timestamp.py
-rw-r--r-- root/root     49530 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/common/wsgi.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/container/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/__init__.py
-rw-r--r-- root/root       893 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/auditor.py
-rw-r--r-- root/root    109234 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/backend.py
-rw-r--r-- root/root     36409 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/reconciler.py
-rw-r--r-- root/root     19206 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/replicator.py
-rw-r--r-- root/root     49283 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/server.py
-rw-r--r-- root/root    121350 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/sharder.py
-rw-r--r-- root/root     30667 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/sync.py
-rw-r--r-- root/root      6843 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/sync_store.py
-rw-r--r-- root/root     15442 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/container/updater.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/de/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/de/LC_MESSAGES/
-rw-r--r-- root/root      4163 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/de/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/en_GB/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/en_GB/LC_MESSAGES/
-rw-r--r-- root/root      3915 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/en_GB/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/es/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/es/LC_MESSAGES/
-rw-r--r-- root/root      3583 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/es/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/fr/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/fr/LC_MESSAGES/
-rw-r--r-- root/root      3202 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/fr/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/it/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/it/LC_MESSAGES/
-rw-r--r-- root/root      3253 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/it/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/ja/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/ja/LC_MESSAGES/
-rw-r--r-- root/root      3893 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/ja/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/ko_KR/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/ko_KR/LC_MESSAGES/
-rw-r--r-- root/root      3384 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/ko_KR/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/pt_BR/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/pt_BR/LC_MESSAGES/
-rw-r--r-- root/root      3346 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/pt_BR/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/ru/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/ru/LC_MESSAGES/
-rw-r--r-- root/root      3783 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/ru/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/tr_TR/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/tr_TR/LC_MESSAGES/
-rw-r--r-- root/root      3067 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/tr_TR/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/zh_CN/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/zh_CN/LC_MESSAGES/
-rw-r--r-- root/root      2975 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/zh_CN/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/zh_TW/
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/locale/zh_TW/LC_MESSAGES/
-rw-r--r-- root/root      2957 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/locale/zh_TW/LC_MESSAGES/swift.po
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/obj/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/__init__.py
-rw-r--r-- root/root     23531 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/auditor.py
-rw-r--r-- root/root    164464 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/diskfile.py
-rw-r--r-- root/root     21009 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/expirer.py
-rw-r--r-- root/root     17298 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/mem_diskfile.py
-rw-r--r-- root/root      2000 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/mem_server.py
-rw-r--r-- root/root     71156 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/reconstructor.py
-rw-r--r-- root/root     51656 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/replicator.py
-rw-r--r-- root/root     67693 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/server.py
-rw-r--r-- root/root     24684 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/ssync_receiver.py
-rw-r--r-- root/root     24703 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/ssync_sender.py
-rw-r--r-- root/root     33431 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/updater.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/obj/watchers/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/watchers/__init__.py
-rw-r--r-- root/root      8608 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/obj/watchers/dark_data.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/proxy/
-rw-r--r-- root/root         0 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/__init__.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./usr/lib/python3/dist-packages/swift/proxy/controllers/
-rw-r--r-- root/root       982 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/controllers/__init__.py
-rw-r--r-- root/root      8391 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/controllers/account.py
-rw-r--r-- root/root    102494 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/controllers/base.py
-rw-r--r-- root/root     37114 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/controllers/container.py
-rw-r--r-- root/root      3859 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/controllers/info.py
-rw-r--r-- root/root    149318 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/controllers/obj.py
-rw-r--r-- root/root     36299 2024-03-15 15:01 ./usr/lib/python3/dist-packages/swift/proxy/server.py
drwxr-xr-x root/root         0 2026-12-04 23:56 ./var/cache/swift/

========== DEPENDENCIAS ==========
adduser, libjerasure2, python3-cryptography (>= 2.0.2), python3-dnspython (>= 1.15.0), python3-eventlet (>= 0.25.0), python3-greenlet (>= 0.4.10), python3-keystonemiddleware (>= 4.17.0), python3-lxml (>= 3.4.1), python3-netifaces (>= 0.8), python3-pastedeploy (>= 2.0.0), python3-pyeclib (>= 1.3.1), python3-requests (>= 2.14.2), python3-six (>= 1.10.0), python3-xattr (>= 0.4), python3:any
(venv-kolla) administrador@lab-aio:/tmp$ cd /tmp

apt-get download swift

echo
echo "========== CONTENIDO DEL PAQUETE SWIFT =========="

DEB=$(find /tmp -maxdepth 1 -name 'swift_*.deb' -print -quit)

dpkg-deb -c "$DEB" | grep -E 'swift-ring-builder|ringbuilder'

echo
echo "========== DEPENDENCIAS =========="

dpkg-deb -f "$DEB" Depends
Get:1 http://archive.ubuntu.com/ubuntu noble-updates/main amd64 swift all 2.33.0-0ubuntu1.2 [25.6 kB]
Fetched 25.6 kB in 0s (103 kB/s)

========== CONTENIDO DEL PAQUETE SWIFT ==========
-rwxr-xr-x root/root      1103 2026-12-04 23:56 ./usr/bin/swift-ring-builder
-rwxr-xr-x root/root       734 2026-12-04 23:56 ./usr/bin/swift-ring-builder-analyzer
-rw-r--r-- root/root      3171 2026-12-04 23:56 ./usr/share/man/man1/swift-ring-builder.1.gz

========== DEPENDENCIAS ==========
python3-swift (= 2.33.0-0ubuntu1.2), python3:any
(venv-kolla) administrador@lab-aio:/tmp$ sudo apt install swift


Se utilizo el siguiente proceso para la creacion de anillos


#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# OPENSTACK SWIFT - GENERACION NATIVA DE ANILLOS
# Kolla-Ansible 18.8.1 / OpenStack Caracal 2024.1
# ==========================================================

RING_BUILDER="/usr/bin/swift-ring-builder"
CONFIG_DIR="/etc/kolla/config/swift"

REPLICAS=3
PART_POWER=10
MIN_PART_HOURS=1

DISKS=(0 1 2)

# ----------------------------------------------------------
# 1. Obtener parametros de globals.yml
# ----------------------------------------------------------

NET_IFACE="$(awk -F'"' '/^network_interface:/ {print $2}' /etc/kolla/globals.yml)"

if [[ -z "${NET_IFACE}" ]]; then
    echo "ERROR: No se encontro network_interface en globals.yml"
    exit 1
fi

STORAGE_IP="$(
    ip -4 -o addr show dev "${NET_IFACE}" |
    awk '{print $4}' |
    cut -d/ -f1 |
    head -n1
)"

if [[ -z "${STORAGE_IP}" ]]; then
    echo "ERROR: No se pudo obtener STORAGE_IP desde ${NET_IFACE}"
    exit 1
fi

# ----------------------------------------------------------
# 2. Validar herramienta y permisos
# ----------------------------------------------------------

if [[ ! -x "${RING_BUILDER}" ]]; then
    echo "ERROR: No existe ${RING_BUILDER}"
    exit 1
fi

if [[ ! -w /etc/kolla ]]; then
    echo "ERROR: El usuario no tiene permisos de escritura en /etc/kolla"
    exit 1
fi

# ----------------------------------------------------------
# 3. Mostrar configuracion
# ----------------------------------------------------------

echo "=========================================================="
echo "          GENERACION DE ANILLOS SWIFT"
echo "=========================================================="

echo "Interfaz:       ${NET_IFACE}"
echo "STORAGE_IP:     ${STORAGE_IP}"
echo "Ring Builder:   ${RING_BUILDER}"
echo "Part power:     ${PART_POWER}"
echo "Replicas:       ${REPLICAS}"
echo "Min part hours: ${MIN_PART_HOURS}"
echo "Dispositivos:   ${DISKS[*]}"

# ----------------------------------------------------------
# 4. Crear directorio
# ----------------------------------------------------------

mkdir -p "${CONFIG_DIR}"

# Evitar sobrescribir anillos existentes
for ring in object account container; do
    if [[ -e "${CONFIG_DIR}/${ring}.builder" ||
          -e "${CONFIG_DIR}/${ring}.ring.gz" ]]; then
        echo
        echo "ERROR: Ya existen archivos del anillo ${ring}."
        echo "No se modificara ningun anillo."
        echo "Revisa ${CONFIG_DIR} antes de continuar."
        exit 1
    fi
done

# ----------------------------------------------------------
# 5. Crear los tres builders
# ----------------------------------------------------------

echo
echo "========== CREACION DE BUILDERS =========="

for ring in object account container; do
    echo "Creando ${ring}.builder..."

    "${RING_BUILDER}" \
        "${CONFIG_DIR}/${ring}.builder" \
        create "${PART_POWER}" "${REPLICAS}" "${MIN_PART_HOURS}"
done

# ----------------------------------------------------------
# 6. Agregar dispositivos a los anillos
# ----------------------------------------------------------

echo
echo "========== REGISTRO DE DISPOSITIVOS =========="

for i in "${DISKS[@]}"; do

    echo "Registrando dispositivo d${i}..."

    "${RING_BUILDER}" \
        "${CONFIG_DIR}/object.builder" \
        add "r1z1-${STORAGE_IP}:6000/d${i}" 1

    "${RING_BUILDER}" \
        "${CONFIG_DIR}/account.builder" \
        add "r1z1-${STORAGE_IP}:6001/d${i}" 1

    "${RING_BUILDER}" \
        "${CONFIG_DIR}/container.builder" \
        add "r1z1-${STORAGE_IP}:6002/d${i}" 1

done

# ----------------------------------------------------------
# 7. Rebalancear los tres anillos
# ----------------------------------------------------------

echo
echo "========== REBALANCEO =========="

for ring in object account container; do

    echo "Rebalanceando ${ring}..."

    "${RING_BUILDER}" \
        "${CONFIG_DIR}/${ring}.builder" \
        rebalance

done

# ----------------------------------------------------------
# 8. Mostrar archivos generados
# ----------------------------------------------------------

echo
echo "========== ARCHIVOS GENERADOS =========="

ls -lh "${CONFIG_DIR}"

echo
echo "========== VALIDACION DE ANILLOS =========="

for ring in object account container; do

    echo
    echo "----- ${ring} -----"

    "${RING_BUILDER}" "${CONFIG_DIR}/${ring}.builder"

done

echo
echo "Proceso finalizado."
