# Copyright (c) 2026-present, Meta Platforms, Inc. and affiliates.
# All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

require './spec/spec_helper'

recipe 'fb_nscd::default', :unsupported => [:mac_os_x] do |tc|
  let(:chef_run) do
    tc.chef_run
  end

  context 'with default attributes (all caches disabled)' do
    it 'disables and removes nscd' do
      chef_run.converge(described_recipe)
      expect(chef_run).to include_recipe('fb_nscd::packages')
      expect(chef_run).not_to upgrade_package('nscd')
      expect(chef_run).not_to create_template('/etc/nscd.conf')
      expect(chef_run).not_to enable_service('nscd')
      expect(chef_run).not_to start_service('nscd')
      expect(chef_run).to stop_service('disable nscd').
        with(:service_name => 'nscd')
      expect(chef_run).to disable_service('disable nscd').
        with(:service_name => 'nscd')
      expect(chef_run).to remove_package('remove nscd').
        with(:package_name => 'nscd')
    end
  end

  context 'when a cache is enabled' do
    let(:chef_run) do
      tc.chef_run.converge(described_recipe) do |node|
        node.default['fb_nscd']['passwd']['enable-cache'] = true
      end
    end

    it 'upgrades nscd, renders /etc/nscd.conf, and enables/starts nscd' do
      expect(chef_run).to include_recipe('fb_nscd::packages')
      expect(chef_run).to upgrade_package('nscd')
      expect(chef_run).to create_template('/etc/nscd.conf').with(
        :owner => 'root',
        :group => 'root',
        :mode => '0644',
        :source => 'nscd.conf.erb',
      )
      expect(chef_run.template('/etc/nscd.conf')).to notify('service[nscd]').
        to(:restart).immediately
      expect(chef_run).to enable_service('nscd')
      expect(chef_run).to start_service('nscd')
      expect(chef_run).not_to stop_service('disable nscd')
      expect(chef_run).not_to remove_package('remove nscd')
    end

    it 'subscribes service[nscd] to template[/etc/nsswitch.conf]' do
      notifs = chef_run.run_context.
               immediate_notification_collection['template[/etc/nsswitch.conf]']
      expect(notifs.map { |n| [n.resource.to_s, n.action] }).to include(
        ['service[nscd]', :restart],
      )
    end

    it 'does not subscribe service[nscd] to template[/etc/ldap.conf]' do
      %i{
        before_notification_collection
        immediate_notification_collection
        delayed_notification_collection
      }.each do |collection|
        notifs = chef_run.run_context.public_send(collection)[
          'template[/etc/ldap.conf]'
        ]
        expect(notifs).to be_empty
      end
    end
  end
end
