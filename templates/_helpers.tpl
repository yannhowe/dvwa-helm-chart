{{/*
Expand the name of the chart.
*/}}
{{- define "dvwa.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "dvwa.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Chart label helper.
*/}}
{{- define "dvwa.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" -}}
{{- end -}}

{{/*
Common labels.
*/}}
{{- define "dvwa.labels" -}}
helm.sh/chart: {{ include "dvwa.chart" . }}
{{ include "dvwa.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels.
*/}}
{{- define "dvwa.selectorLabels" -}}
app.kubernetes.io/name: {{ include "dvwa.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
MariaDB specific naming helpers.
*/}}
{{- define "dvwa.mariadb.fullname" -}}
{{- printf "%s-mariadb" (include "dvwa.fullname" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "dvwa.mariadb.selectorLabels" -}}
app.kubernetes.io/name: {{ include "dvwa.name" . }}-mariadb
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "dvwa.mariadb.labels" -}}
helm.sh/chart: {{ include "dvwa.chart" . }}
{{ include "dvwa.mariadb.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
{{- end -}}

{{/*
Determine the name of the secret containing MariaDB credentials.
*/}}
{{- define "dvwa.mariadb.secretName" -}}
{{- if .Values.mariadb.auth.existingSecret -}}
{{- .Values.mariadb.auth.existingSecret -}}
{{- else -}}
{{- printf "%s-credentials" (include "dvwa.mariadb.fullname" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/*
Service account name helper.
*/}}
{{- define "dvwa.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{- default (include "dvwa.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- default "default" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}
