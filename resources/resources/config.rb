# Cookbook:: k2http
# Resource:: config

actions :add, :remove
default_action :add

attribute :user, kind_of: String, default: 'k2http'
attribute :logdir, kind_of: String, default: '/var/log/k2http'
