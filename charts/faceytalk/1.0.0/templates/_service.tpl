{{- define "faceytalk.service" -}}
service:
  faceytalk:
    enabled: true
    primary: true
    type: NodePort
    targetSelector: faceytalk
    ports:
      webui:
        enabled: true
        primary: true
        port: {{ .Values.faceytalkNetwork.webPort }}
        nodePort: {{ .Values.faceytalkNetwork.webPort }}
        targetPort: 3000
        targetSelector: faceytalk
{{- end -}}
