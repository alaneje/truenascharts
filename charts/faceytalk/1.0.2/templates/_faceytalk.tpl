{{- define "faceytalk.secrets" -}}
  {{- if not .Values.faceytalkConfig.databaseUrl -}}
    {{- fail "Facey Talk Server - Expected non-empty <faceytalkConfig.databaseUrl> (DATABASE_URL)" -}}
  {{- end -}}
  {{- if not .Values.faceytalkConfig.nextAuthSecret -}}
    {{- fail "Facey Talk Server - Expected non-empty <faceytalkConfig.nextAuthSecret> (NEXTAUTH_SECRET)" -}}
  {{- end -}}
secret:
  faceytalk-secrets:
    enabled: true
    data:
      DATABASE_URL: {{ .Values.faceytalkConfig.databaseUrl | quote }}
      NEXTAUTH_SECRET: {{ .Values.faceytalkConfig.nextAuthSecret | quote }}
{{- if .Values.faceytalkRegistry.enablePullSecret }}
imagePullSecret:
  ghcr:
    enabled: true
    targetSelectAll: true
    data:
      registry: "ghcr.io"
      username: {{ .Values.faceytalkRegistry.username | quote }}
      password: {{ .Values.faceytalkRegistry.password | quote }}
      email: {{ .Values.faceytalkRegistry.email | quote }}
{{- end }}
{{- end -}}

{{- define "faceytalk.workload" -}}
workload:
  faceytalk:
    enabled: true
    primary: true
    type: Deployment
    podSpec:
      hostNetwork: false
      containers:
        faceytalk:
          enabled: true
          primary: true
          imageSelector: image
          securityContext:
            runAsUser: 568
            runAsGroup: 568
            runAsNonRoot: true
            readOnlyRootFilesystem: false
            allowPrivilegeEscalation: false
          env:
            NODE_ENV: "production"
            PORT: "3000"
            HOSTNAME: "0.0.0.0"
            DATABASE_URL:
              secretKeyRef:
                name: faceytalk-secrets
                key: DATABASE_URL
            NEXTAUTH_SECRET:
              secretKeyRef:
                name: faceytalk-secrets
                key: NEXTAUTH_SECRET
            {{- if .Values.faceytalkOptional.nextAuthUrl }}
            NEXTAUTH_URL: {{ .Values.faceytalkOptional.nextAuthUrl | quote }}
            {{- end }}
          {{- with .Values.faceytalkOptional.additionalEnvs }}
          envList:
            {{- range $env := . }}
            - name: {{ $env.name | quote }}
              value: {{ $env.value | quote }}
            {{- end }}
          {{- end }}
          probes:
            liveness:
              enabled: true
              type: http
              port: 3000
              path: /api/health
            readiness:
              enabled: true
              type: http
              port: 3000
              path: /api/health
            startup:
              enabled: true
              type: http
              port: 3000
              path: /api/health
{{- end -}}
