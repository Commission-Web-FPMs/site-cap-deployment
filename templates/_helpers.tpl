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
    value: {{ ternary "false" "true" (not (empty .Values.reviewDatabase)) | quote }}
  {{- if .Values.reviewDatabase }}
  {{- if or (ne .Release.Namespace "site-cap-main") (not (regexMatch "^site_cap_review_[0-9]{8}$" .Values.reviewDatabase)) }}
    {{- fail "Only a dedicated review copy is permitted on MAIN" }}
  {{- end }}
  - name: CAP_REVIEW_DATABASE
    value: {{ .Values.reviewDatabase | quote }}
  {{- end }}
  - name: MAIL_SUPPRESS_SEND
    value: "true"
  {{- if eq .Chart.Name "site-cap" }}
  - name: DATA_DIR
    value: {{ if .Values.reviewDatabase }}{{ printf "/data/review-%s" (trimPrefix "site_cap_review_" .Values.reviewDatabase) | quote }}{{ else }}"/data"{{ end }}
  {{- end }}
resources:
  requests: {cpu: 40m, memory: 96Mi}
  limits: {cpu: 500m, memory: 256Mi}
volumeMounts:
  - {name: tmp, mountPath: /tmp}
  {{- if eq .Chart.Name "site-cap" }}
  - name: data
    mountPath: /data
    readOnly: {{ not (empty .Values.reviewDatabase) }}
  {{- end }}
{{- end }}
