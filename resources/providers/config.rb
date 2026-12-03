# Cookbook:: k2http
# Provider:: config

include K2http::Helper

action :add do
  begin
    user = new_resource.user
    logdir = new_resource.logdir

    # the old k2http package ships the same unit file as redborder-k2http
    dnf_package 'k2http' do
      action :remove
    end

    dnf_package 'redborder-k2http' do
      action :upgrade
    end

    # restart k2http when a new kafka2x is installed
    dnf_package 'kafka2x' do
      action :upgrade
      notifies :restart, 'service[k2http]', :delayed
    end

    execute 'create_user' do
      command "/usr/sbin/useradd -r #{user} -s /sbin/nologin"
      ignore_failure true
      not_if "getent passwd #{user}"
    end

    directory logdir do
      owner user
      group group
      mode '0770'
      action :create
    end

    directory '/etc/k2http' do
      owner user
      group group
      mode '0755'
    end

    # generate k2http config
    template '/etc/k2http/config.json' do
      source 'k2http_config.json.erb'
      owner user
      group user
      mode '0644'
      cookbook 'k2http'
      notifies :restart, 'service[k2http]'
    end

    file '/etc/k2http/config.yml' do
      action :delete
    end

    service 'k2http' do
      service_name 'k2http'
      ignore_failure true
      supports status: true, reload: true, restart: true, enable: true
      action [:start, :enable]
    end

    Chef::Log.info('K2http cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    service 'k2http' do
      service_name 'k2http'
      ignore_failure true
      supports status: true, enable: true
      action [:stop, :disable]
    end

    Chef::Log.info('K2http cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end
