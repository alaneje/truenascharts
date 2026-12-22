{{- define "accountable.secrets" -}}
  {{- if not .Values.accountableConfig.databaseUrl -}}
    {{- fail "Accountable - Expected non-empty <accountableConfig.databaseUrl> (DATABASE_URL)" -}}
  {{- end -}}
  {{- if not .Values.accountableConfig.nextAuthSecret -}}
    {{- fail "Accountable - Expected non-empty <accountableConfig.nextAuthSecret> (NEXTAUTH_SECRET)" -}}
  {{- end -}}
secret:
  accountable-secrets:
    enabled: true
    data:
      DATABASE_URL: {{ .Values.accountableConfig.databaseUrl | quote }}
      NEXTAUTH_SECRET: {{ .Values.accountableConfig.nextAuthSecret | quote }}
      {{- if .Values.accountableOptional.encryptionKey }}
      ACCOUNTABLE_ENCRYPTION_KEY: {{ .Values.accountableOptional.encryptionKey | quote }}
      {{- end }}
{{- if .Values.accountableRegistry.enablePullSecret }}
imagePullSecret:
  ghcr:
    enabled: true
    targetSelectAll: true
    data:
      registry: "ghcr.io"
      username: {{ .Values.accountableRegistry.username | quote }}
      password: {{ .Values.accountableRegistry.password | quote }}
      email: {{ .Values.accountableRegistry.email | quote }}
{{- end }}
{{- end -}}

{{- define "accountable.workload" -}}
workload:
  accountable:
    enabled: true
    primary: true
    type: Deployment
    podSpec:
      hostNetwork: false
      containers:
        accountable:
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
            PORT: "3005"
            HOSTNAME: "0.0.0.0"
            DATABASE_URL:
              secretKeyRef:
                name: accountable-secrets
                key: DATABASE_URL
            NEXTAUTH_SECRET:
              secretKeyRef:
                name: accountable-secrets
                key: NEXTAUTH_SECRET
            {{- if .Values.accountableOptional.nextAuthUrl }}
            NEXTAUTH_URL: {{ .Values.accountableOptional.nextAuthUrl | quote }}
            {{- end }}
            {{- if .Values.accountableOptional.encryptionKey }}
            ACCOUNTABLE_ENCRYPTION_KEY:
              secretKeyRef:
                name: accountable-secrets
                key: ACCOUNTABLE_ENCRYPTION_KEY
            {{- end }}
          {{- with .Values.accountableOptional.additionalEnvs }}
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
              port: 3005
              path: /api/health
            readiness:
              enabled: true
              type: http
              port: 3005
              path: /api/health
            startup:
              enabled: true
              type: http
              port: 3005
              path: /api/health
{{- end -}}
