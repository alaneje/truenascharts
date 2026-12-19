{{- define "accountable.service" -}}
service:
  accountable:
    enabled: true
    primary: true
    type: NodePort
    targetSelector: accountable
    ports:
      webui:
        enabled: true
        primary: true
        port: {{ .Values.accountableNetwork.webPort }}
        nodePort: {{ .Values.accountableNetwork.webPort }}
        targetPort: 3005
        targetSelector: accountable
{{- end -}}
