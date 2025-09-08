## Latest WordPress, no plugins
```
docker build -t my-wp .
```
## WordPress 6.6 with Classic Editor (latest version)
```
docker build --build-arg WP_VERSION=6.6 --build-arg PLUGINS="classic-editor" -t my-wp .
```
## WordPress 6.6 with multiple plugins, some pinned
```
docker build \
  --build-arg WP_VERSION=6.6 \
  --build-arg PLUGINS="classic-editor:1.6.3 jetpack wordfence:7.10.4" \
  -t my-wp .
```
