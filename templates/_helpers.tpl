{{- define "backend.settings" -}}
securityContext:
  allowPrivilegeEscalation: false
  capabilities: {drop: ["ALL"]}
  readOnlyRootFilesystem: true
envFrom:
  - secretRef: {name: backend-credentials}
env:
  - name: PUBLIC_BASE_URL
    value: {{ printf "https://%s" .Values.hostname | quote }}
  - name: OIDC_ISSUER
    value: {{ printf "https://auth.fede.fpms.ac.be/application/o/%s/" .Release.Namespace | quote }}
  - name: OIDC_CLIENT_ID
    value: {{ .Release.Namespace | quote }}
  - name: CAP_VALIDATION
    value: "true"
  - name: MAIL_SUPPRESS_SEND
    value: "true"
  {{- if eq .Chart.Name "site-cap" }}
  - name: DATA_DIR
    value: /data
  {{- end }}
resources:
  requests: {cpu: 40m, memory: 96Mi}
  limits: {cpu: 500m, memory: 256Mi}
volumeMounts:
  - {name: tmp, mountPath: /tmp}
  {{- if eq .Chart.Name "site-cap" }}
  - {name: data, mountPath: /data}
  {{- end }}
{{- end }}
