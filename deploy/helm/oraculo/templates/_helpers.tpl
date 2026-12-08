{{/*
Helpers do chart oraculo — nomes e labels padronizados
*/}}
{{- define "oraculo.labels" -}}
app.kubernetes.io/part-of: oraculo-digital
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}