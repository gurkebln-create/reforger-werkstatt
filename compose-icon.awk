# Modify only the icon label within the known compose service.
FNR==NR {
 if ($0 ~ /^  [A-Za-z0-9_-]+:[[:space:]]*$/) inservice=($0 ~ /^  reforger-werkstatt:[[:space:]]*$/)
 if (inservice && $0 ~ /^  reforger-werkstatt:[[:space:]]*$/) services++
 if (inservice && $0 ~ /^    container_name:[[:space:]]*reforger-werkstatt[[:space:]]*$/) names++
 if (inservice && $0 ~ /^    [^ ]/) inlabels=0
 if (inservice && $0 ~ /^    labels:[[:space:]]*$/) { labels++; inlabels=1 }
 if (inservice && inlabels && $0 ~ /^      -[[:space:]]/) listlabels=1
 if (inservice && $0 ~ /net[.]unraid[.]docker[.]icon/) {
  keys++
  if ($0 !~ /^      net[.]unraid[.]docker[.]icon:[[:space:]]*/) bad=1
 }
 next
}
FNR==1 {
 if (services!=1 || names!=1 || labels>1 || keys>1 || bad || (labels && listlabels)) {
  print "Compose-Struktur nicht eindeutig; keine Änderung vorgenommen." > "/dev/stderr"
  exit 2
 }
 inservice=0
}
{
 if ($0 ~ /^  [A-Za-z0-9_-]+:[[:space:]]*$/) inservice=($0 ~ /^  reforger-werkstatt:[[:space:]]*$/)
 if (inservice && $0 ~ /^      net[.]unraid[.]docker[.]icon:[[:space:]]*/) {
  print "      net.unraid.docker.icon: \"" icon "\""; next
 }
 print
 if (inservice && labels==1 && keys==0 && $0 ~ /^    labels:[[:space:]]*$/) print "      net.unraid.docker.icon: \"" icon "\""
 if (inservice && labels==0 && $0 ~ /^    container_name:[[:space:]]*reforger-werkstatt[[:space:]]*$/) {
  print "    labels:"
  print "      net.unraid.docker.icon: \"" icon "\""
 }
}
