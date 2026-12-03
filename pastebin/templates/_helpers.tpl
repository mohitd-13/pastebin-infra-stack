{{/*
Expand the name of the chart.
*/}}
{{- define "pastebin.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "pastebin.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "pastebin.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "pastebin.labels" -}}
helm.sh/chart: {{ include "pastebin.chart" . }}
{{ include "pastebin.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "pastebin.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pastebin.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "pastebin.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "pastebin.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{- define "pastebin.certificateName" -}}
{{- if .Values.certificate.enabled }}
{{- default (include "pastebin.fullname" .) .Values.certificate.name }}
{{- end }}
{{- end }}

{{- define "pastebin.gatewayName" -}}
{{- if .Values.gateway.enabled }}
{{- default (include "pastebin.fullname" .) .Values.gateway.name }}
{{- end }}
{{- end }}

{{- define "pastebin.gatewayAnnotations" -}}
cert-manager.io/cluster-issuer: {{ include "pastebin.certificateName" . }}
{{- end }}

{{- define "pastebin.gatewayParentRef" -}}
- name: {{ include "pastebin.gatewayName" . }}
  sectionName: https
{{- end }}

{{- define "pastebin.hostname" -}}
{{- required ".Values.hostname must be set" .Values.hostname }}
{{- end }}

{{- define "pastebin.gatewayHttpsListener" -}}
- name: https
  port: 443
  protocol: HTTPS
  hostname: {{ include "pastebin.hostname" . }}
  tls:
    mode: Terminate
    certificateRefs:
      - kind: Secret
        name: pastebin-local-tls
  allowedRoutes:
    namespaces:
      from: Same
{{- end }}

{{/*
Create the name of the service name for pastebin ingress to use
*/}}
{{- define "pastebin.frontendServiceName" -}}
{{ printf "%s-frontend" .Release.Name }}
{{- end }}
