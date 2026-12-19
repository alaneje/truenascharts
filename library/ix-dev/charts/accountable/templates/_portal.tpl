{{- define "accountable.portal" -}}
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: portal
data:
  path: "/"
  port: {{ .Values.accountableNetwork.webPort | quote }}
  protocol: "http"
  host: $node_ip
{{- end -}}
