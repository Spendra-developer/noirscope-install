{{- define "noirscope.name" -}}{{ .Release.Name | trunc 50 | trimSuffix "-" }}{{- end }}
{{- define "noirscope.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end }}
{{- define "noirscope.selector" -}}
{ app.kubernetes.io/instance: {{ .root.Release.Name | quote }}, app.kubernetes.io/component: {{ .c }} }
{{- end }}
{{- define "noirscope.secret" -}}{{ .Values.auth.existingSecret | default (include "noirscope.name" .) }}{{- end }}
{{- define "noirscope.podSecurity" -}}
{ runAsNonRoot: true, runAsUser: {{ . }}, runAsGroup: {{ . }}, fsGroup: {{ . }}, seccompProfile: { type: RuntimeDefault } }
{{- end }}
{{- define "noirscope.containerSecurity" -}}
{ allowPrivilegeEscalation: false, readOnlyRootFilesystem: true, capabilities: { drop: [ALL] } }
{{- end }}
{{- define "noirscope.prometheusConfig" -}}
global: { scrape_interval: 30s, evaluation_interval: 30s }
rule_files: [/etc/noirscope/rules/*.yml]
{{- if .Values.alertmanager.enabled }}
alerting:
  alertmanagers:
    - static_configs: [{ targets: ["{{ include "noirscope.name" . }}-alertmanager:9093"] }]
{{- end }}
scrape_configs:
  - job_name: noirscope
    authorization: { credentials_file: /data/scrape-token }
    static_configs: [{ targets: ["localhost:9090"] }]
  {{- if .Values.rbac.create }}
  - job_name: kubelet
    scheme: https
    tls_config: { ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt, insecure_skip_verify: true }
    authorization: { credentials_file: /var/run/secrets/kubernetes.io/serviceaccount/token }
    kubernetes_sd_configs: [{ role: node }]
  - job_name: containers
    scheme: https
    metrics_path: /metrics/cadvisor
    tls_config: { ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt, insecure_skip_verify: true }
    authorization: { credentials_file: /var/run/secrets/kubernetes.io/serviceaccount/token }
    kubernetes_sd_configs: [{ role: node }]
  - job_name: pods
    kubernetes_sd_configs: [{ role: pod }]
    relabel_configs:
      - { source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape], action: keep, regex: "true" }
      - { source_labels: [__meta_kubernetes_pod_phase], action: drop, regex: Pending|Succeeded|Failed }   # finished pods are not outages
      - { source_labels: [__meta_kubernetes_namespace, __meta_kubernetes_pod_label_k8s_app, __meta_kubernetes_pod_annotation_prometheus_io_port], action: drop, regex: "kube-system;kube-dns;10054" }   # GKE offers this port but never answers on it
      - { source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_path], action: replace, regex: (.+), target_label: __metrics_path__ }
      - { source_labels: [__address__, __meta_kubernetes_pod_annotation_prometheus_io_port], action: replace, regex: "([^:]+)(?::\\d+)?;(\\d+)", replacement: "$1:$2", target_label: __address__ }
      - { source_labels: [__meta_kubernetes_namespace], target_label: namespace }
      - { source_labels: [__meta_kubernetes_pod_name], target_label: pod }
  {{- end }}
  {{- with .Values.extraScrapeConfigs }}
  {{- toYaml . | nindent 2 }}
  {{- end }}
{{- end }}
{{- /* Metrics may use half of the volume, or 80% without logs, so they never fill it up. */ -}}
{{- define "noirscope.retentionSize" -}}
{{- if .Values.retentionSize }}{{ .Values.retentionSize }}
{{- else if and .Values.persistence.enabled (regexMatch "^[0-9]+Gi$" .Values.persistence.size) }}{{ mul (trimSuffix "Gi" .Values.persistence.size | int) (ternary 512 819 .Values.logs.enabled) }}MiB
{{- end }}
{{- end }}
{{- define "noirscope.dashboards" -}}
{{- if .Values.rbac.create }}
kubernetes.json: {{ .Files.Get "dashboards/kubernetes.json" | quote }}
{{- end }}
{{- range $name, $body := .Values.dashboards }}
{{ $name }}: {{ $body | quote }}
{{- end }}
{{- end }}
