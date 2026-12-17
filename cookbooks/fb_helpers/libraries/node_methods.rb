# vim: syntax=ruby:expandtab:shiftwidth=2:softtabstop=2:tabstop=2
#
# Copyright (c) 2016-present, Facebook, Inc.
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
#

# Reference: Chef platform_family values
# https://docs.chef.io/infra_language/checking_platforms/#platform_family-values

class Chef
  # Our extensions of the node object
  class Node

    #: () -> bool
    def linux?
      return @_fb_helpers_linux unless @_fb_helpers_linux.nil?
      @_fb_helpers_linux = self['os'] == 'linux'
    end

    #: () -> String
    def major_platform_version
      self['platform_version'].split('.')[0]
    end

    # Param is untyped: the case narrows `ver`, not `version`, so the
    # String branch would pass a union to FB::Version.new(String?).
    #: (untyped) -> FB::Version
    def _canonical_version(version)
      @canonical_version ||= {}

      @canonical_version.fetch(version) do |ver|
        @canonical_version[ver] =
          case ver
          when Integer, Float
            FB::Version.new(version.to_s)
          when String
            FB::Version.new(version)
          when FB::Version
            version
          else
            fail 'fb_helpers: Version comparison can only be performed ' +
              'with strings and numbers'
          end
      end
    end

    #: () -> FB::Version
    def _self_version
      @self_version ||= FB::Version.new(self['platform_version'])
    end

    #: (untyped, ?bool) -> bool
    def os_min_version?(version, full = false)
      if full
        self._self_version >= self._canonical_version(version)
      else
        self._self_version[0] >= self._canonical_version(version)[0]
      end
    end

    #: (untyped, ?bool) -> bool
    def os_max_version?(version, full = false)
      if full
        self._self_version <= self._canonical_version(version)
      else
        self._self_version[0] <= self._canonical_version(version)[0]
      end
    end

    # Is this a RHEL-compatible OS with a version number of
    # `version`
    #: (untyped) -> bool?
    def el_version?(v)
      self.rhel_family? && self._platform_version_helper?(v)
    end

    # Is this a RHEL-compatible OS with a minimum major version number of
    # `version`
    #: (untyped, ?bool) -> bool
    def el_min_version?(version, full = false)
      self.rhel_family? && self.os_min_version?(version, full)
    end

    # Is this a RHEL-compatible OS with a maximum major version number of
    # `version`
    #: (untyped, ?bool) -> bool
    def el_max_version?(version, full = false)
      self.rhel_family? && self.os_max_version?(version, full)
    end

    #: () -> bool
    def rhel_family?
      return @_fb_helpers_rhel_family unless @_fb_helpers_rhel_family.nil?
      @_fb_helpers_rhel_family = self['platform_family'] == 'rhel'
    end

    # DEPRECATED: use rhel_family?
    alias rhel? rhel_family?

    # alias for the el_ variant
    alias rhel_version? el_version?

    # alias for the el_ variant
    alias rhel_min_version? el_min_version?

    # alias for the el_ variant
    alias rhel_max_version? el_max_version?

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel_family7?
      self.rhel_version?(7)
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel_family8?
      self.rhel_version?(8)
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel_family9?
      self.rhel_version?(9)
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel7?
      self.rhel_version?(7)
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel8?
      self.rhel_version?(8)
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel8_8?
      self.rhel_version?('8.8')
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel9?
      self.rhel_version?(9)
    end

    # DEPRECATED: use rhel_version?
    #: () -> bool?
    def rhel10?
      self.rhel_version?(10)
    end

    # DO NOT ADD anymore rhelXX? methods, use rhel_version?

    #: () -> bool
    def centos?
      return @_fb_helpers_centos unless @_fb_helpers_centos.nil?
      @_fb_helpers_centos = self['platform'] == 'centos'
    end

    #: (untyped, ?bool) -> bool
    def centos_min_version?(version, full = false)
      self.centos? && self.os_min_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def centos_max_version?(version, full = false)
      self.centos? && self.os_max_version?(version, full)
    end

    #: (untyped) -> bool?
    def centos_version?(v)
      self.centos? && self._platform_version_helper?(v)
    end

    # DEPRECATED: use centos_version?
    #: () -> bool?
    def centos5?
      self.centos_version?(5)
    end

    # DEPRECATED: use centos_version?
    #: () -> bool?
    def centos6?
      self.centos_version?(6)
    end

    # DEPRECATED: use centos_version?
    #: () -> bool?
    def centos7?
      self.centos_version?(7)
    end

    # DEPRECATED: use centos_version?
    #: () -> bool?
    def centos8?
      self.centos_version?(8)
    end

    # DEPRECATED: use centos_version?
    #: () -> bool?
    def centos9?
      self.centos_version?(9)
    end

    # DEPRECATED: use centos_version?
    #: () -> bool?
    def centos10?
      self.centos_version?(10)
    end

    # DO NOT ADD anymore centosXX? methods, use rhel_version?

    #: () -> bool
    def rocky?
      return @_fb_helpers_rocky unless @_fb_helpers_rocky.nil?
      @_fb_helpers_rocky = self['platform'] == 'rocky'
    end

    #: (untyped, ?bool) -> bool
    def rocky_max_version?(version, full = false)
      self.rocky? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def rocky_min_version?(version, full = false)
      self.rocky? && self.os_min_version?(version, full)
    end

    #: () -> bool
    def almalinux?
      return @_fb_helpers_almalinux unless @_fb_helpers_almalinux.nil?
      @_fb_helpers_almalinux = self['platform'] == 'almalinux'
    end

    #: (untyped, ?bool) -> bool
    def almalinux_max_version?(version, full = false)
      self.almalinux? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def almalinux_min_version?(version, full = false)
      self.almalinux? && self.os_min_version?(version, full)
    end

    #: (untyped) -> bool?
    def almalinux_version?(v)
      self.almalinux? && self._platform_version_helper?(v)
    end

    #: () -> bool
    def redhat?
      return @_fb_helpers_redhat unless @_fb_helpers_redhat.nil?
      @_fb_helpers_redhat = self['platform'] == 'redhat'
    end

    #: (untyped, ?bool) -> bool
    def redhat_max_version?(version, full = false)
      self.redhat? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def redhat_min_version?(version, full = false)
      self.redhat? && self.os_min_version?(version, full)
    end

    #: (untyped) -> bool?
    def redhat_version?(v)
      self.redhat? && self._platform_version_helper?(v)
    end

    # DEPRECATED: use redhat_version?
    #: () -> bool?
    def redhat6?
      self.redhat_version?(6)
    end

    # DEPRECATED: use redhat_version?
    #: () -> bool?
    def redhat7?
      self.redhat_version?(7)
    end

    # DEPRECATED: use redhat_version?
    #: () -> bool?
    def redhat8?
      self.redhat_version?(8)
    end

    # DEPRECATED: use redhat_version?
    #: () -> bool?
    def redhat9?
      self.redhat_version?(9)
    end

    # DEPRECATED: use redhat_version?
    #: () -> bool?
    def redhat10?
      self.redhat_version?(10)
    end

    # DO NOT ADD anymore redhatXX? methods, use redhat_version?

    #: () -> bool
    def oracle?
      return @_fb_helpers_oracle unless @_fb_helpers_oracle.nil?
      @_fb_helpers_oracle = self['platform'] == 'oracle'
    end

    #: (untyped, ?bool) -> bool
    def oracle_max_version?(version, full = false)
      self.oracle? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def oracle_min_version?(version, full = false)
      self.oracle? && self.os_min_version?(version, full)
    end

    #: (untyped) -> bool?
    def oracle_version?(v)
      self.oracle? && self._platform_version_helper?(v)
    end

    # DEPRECATED: use oracle_version?
    #: () -> bool?
    def oracle5?
      self.oracle_version?(5)
    end

    # DEPRECATED: use oracle_version?
    #: () -> bool?
    def oracle6?
      self.oracle_version?(6)
    end

    # DEPRECATED: use oracle_version?
    #: () -> bool?
    def oracle7?
      self.oracle_version?(7)
    end

    # DEPRECATED: use oracle_version?
    #: () -> bool?
    def oracle8?
      self.oracle_version?(8)
    end

    # DEPRECATED: use oracle_version?
    #: () -> bool?
    def oracle9?
      self.oracle_version?(9)
    end

    # DEPRECATED: use oracle_version?
    #: () -> bool?
    def oracle10?
      self.oracle_version?(10)
    end

    # DO NOT ADD anymore redhatXX? methods, use _version?

    #: () -> bool
    def fedora_family?
      return @_fb_helpers_fedora_family unless @_fb_helpers_fedora_family.nil?
      @_fb_helpers_fedora_family = self['platform_family'] == 'fedora'
    end

    #: () -> bool
    def fedora?
      return @_fb_helpers_fedora unless @_fb_helpers_fedora.nil?
      @_fb_helpers_fedora = self['platform'] == 'fedora'
    end

    #: (untyped) -> bool?
    def fedora_version?(v)
      self.fedora? && self._platform_version_helper?(v)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora27?
      self.fedora_version?(27)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora28?
      self.fedora_version?(28)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora29?
      self.fedora_version?(29)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora30?
      self.fedora_version?(30)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora31?
      self.fedora_version?(31)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora32?
      self.fedora_version?(32)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora33?
      self.fedora_version?(33)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora34?
      self.fedora_version?(34)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora35?
      self.fedora_version?(35)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora36?
      self.fedora_version?(36)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora37?
      self.fedora_version?(37)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora38?
      self.fedora_version?(38)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora39?
      self.fedora_version?(39)
    end

    # DEPRECATED: Use fedora_version?
    #: () -> bool?
    def fedora40?
      self.fedora_version?(40)
    end

    # DO NOT ADD MORE fedoraXX? methods - use `fedora_version?`

    #: (untyped, ?bool) -> bool
    def fedora_max_version?(version, full = false)
      self.fedora? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def fedora_min_version?(version, full = false)
      self.fedora? && self.os_min_version?(version, full)
    end

    #: () -> bool
    def eln?
      # ELN recently changed to ship ID=eln in /etc/os-release, but we need to
      # support this and the old scheme for detecting if this system is ELN
      return true if self['platform'] == 'eln'
      self['platform'] == 'fedora' &&
        self['os_release'] &&
        self['os_release']['variant_id'] &&
        self['os_release']['variant_id'] == 'eln'
    end

    #: () -> bool
    def debian_family?
      return @_fb_helpers_debian_family unless @_fb_helpers_debian_family.nil?
      # NOTE: In general we should *not* pass node to the ChefUtils
      # helpers. However, fb_helpers functions are called from specs
      # with no context, so this is needed _only_ for the unittests
      # to work. So it's right here, but do NOT copy this pattern
      # elsewhere.
      @_fb_helpers_debian_family = ChefUtils.debian?(self)
    end

    #: () -> bool
    def debian?
      return @_fb_helpers_debian unless @_fb_helpers_debian.nil?
      @_fb_helpers_debian = self['platform'] == 'debian'
    end

    #: () -> bool
    def debian_sid?
      debian? && self['platform_version'].include?('sid')
    end

    #: (untyped, ?bool) -> bool
    def debian_max_version?(version, full = false)
      self.debian? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def debian_min_version?(version, full = false)
      self.debian? &&
        (self.debian_sid? || self.os_min_version?(version, full))
    end

    #: () -> bool
    def ubuntu?
      return @_fb_helpers_ubuntu unless @_fb_helpers_ubuntu.nil?
      @_fb_helpers_ubuntu = self['platform'] == 'ubuntu'
    end

    # If it includes a dot, compares version exactly.
    # If it does not contain a dot, ensures the value
    # is either the same, or starts with that verison and a dot
    #: (Integer | Float | String) -> bool?
    def _platform_version_helper?(v)
      case v
      when Integer, String
        v = v.to_s
        # If they're exactly equal as strings, that's just true always
        return true if self['platform_version'] == v

        if v.include?('.')
          # If there's a dot, expect exact match, and if we're here
          # that's not true, so return false
          false
        else
          # If there's no dot and it's not exact match,
          # then check it matches the major version
          self['platform_version'].start_with?("#{v}.")
        end
      when Float
        # this is needed so that 24.4 matches 24.04 - converts
        # it all into FB::Version and does the right thing
        self._self_version == v.to_s
      end
    end

    #: (untyped) -> bool?
    def ubuntu_version?(v)
      ubuntu_platform? && self._platform_version_helper?(v)
    end

    #: (untyped, ?bool) -> bool
    def ubuntu_max_version?(version, full = false)
      self.ubuntu? && self.os_max_version?(version, full)
    end

    #: (untyped, ?bool) -> bool
    def ubuntu_min_version?(version, full = false)
      self.ubuntu? && self.os_min_version?(version, full)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu12?
      self.ubuntu_version?(12)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu14?
      self.ubuntu_version?(14)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu15?
      self.ubuntu_version?(15)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu16?
      self.ubuntu_version?(16)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu1610?
      self.ubuntu_version?(16.10)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu17?
      self.ubuntu_version?(17)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu1704?
      self.ubuntu_version?(17.04)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu18?
      self.ubuntu_version?(18)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu1804?
      self.ubuntu_version?(18.04)
    end

    # DEPRECATED: Use ubuntu_version?
    #: () -> bool?
    def ubuntu20?
      self.ubuntu_version?(20)
    end

    # DO NOT ADD ADDITIONAL ubuntuXX? methods, use ubuntu_version?

    #: () -> bool
    def linuxmint?
      return @_fb_helpers_linuxmint unless @_fb_helpers_linuxmint.nil?
      @_fb_helpers_linuxmint = self['platform'] == 'linuxmint'
    end

    #: () -> bool
    def arch_family?
      return @_fb_helpers_arch_family unless @_fb_helpers_arch_family.nil?
      @_fb_helpers_arch_family = self['platform_family'] == 'arch'
    end

    #: () -> bool
    def arch?
      return @_fb_helpers_arch unless @_fb_helpers_arch.nil?
      @_fb_helpers_arch = self['platform'] == 'arch'
    end

    #: () -> bool
    def macos?
      return @_fb_helpers_macos unless @_fb_helpers_macos.nil?
      @_fb_helpers_macos = self['platform'] == 'mac_os_x'
    end

    alias macosx? macos?

    #: (untyped) -> bool?
    def macos_version?(v)
      macos? && self._platform_version_helper?(v)
    end

    # DEPRECATED: Use macos_version?
    #: () -> bool?
    def macos10?
      self.macos_version?(10)
    end

    # DEPRECATED: Use macos_version?
    #: () -> bool?
    def macos11?
      self.macos_version?(11)
    end

    # DEPRECATED: Use macos_version?
    #: () -> bool?
    def macos12?
      self.macos_version?(12)
    end

    # DEPRECATED: Use macos_version?
    #: () -> bool?
    def macos13?
      self.macos_version?(13)
      macos? && self['platform_version'].start_with?('13.')
    end

    # DEPRECATED: Use macos_version?
    #: () -> bool?
    def macos14?
      self.macos_version?(14)
    end

    # DEPRECATED: Use macos_version?
    # This function... has never worked. You can't >= a string...
    #: () -> bool
    def macos15v4plus?
      macos? && self['platform_version'] >= '15.4'
    end

    # DEPRECATED: Use macos_version?
    #: () -> bool?
    def macos15?
      self.macos_version?(15)
    end

    # DO NOT ADD ADDITIONAL macosXX? methods, use maco_version?

    #: () -> bool
    def mac_mini_2018?
      macos? && self['hardware']['machine_model'] == 'Macmini8,1'
    end

    #: () -> bool
    def mac_mini_2020?
      macos? && self['hardware']['machine_model'] == 'Macmini9,1'
    end

    #: () -> bool
    def windows?
      return @_fb_helpers_windows unless @_fb_helpers_windows.nil?
      @_fb_helpers_windows = self['platform_family'] == 'windows'
    end

    #: () -> bool
    def windows_desktop?
      windows? && self['kernel']['product_type'] == 'Workstation'
    end

    #: () -> bool
    def windows8?
      windows_desktop? && self['platform_version'].start_with?('6.2')
    end

    #: () -> bool
    def windows8_1?
      windows_desktop? && self['platform_version'].start_with?('6.3')
    end

    #: () -> bool
    def windows10?
      windows_desktop? && self['platform_version'].start_with?('10.0.1')
    end

    #: () -> bool
    def windows11?
      windows_desktop? && self['platform_version'].start_with?('10.0.2')
    end

    #: () -> bool
    def windows10_or_newer?
      windows_desktop? &&
        self._self_version >= self._canonical_version('10.0.1')
    end

    #: () -> bool
    def windows_server?
      windows? && self['kernel']['product_type'] == 'Server'
    end

    #: () -> bool
    def windows2008?
      windows_server? && self['platform_version'] == '6.0'
    end

    #: () -> bool
    def windows2008r2?
      windows_server? && self['platform_version'] == '6.1.7600'
    end

    #: () -> bool
    def windows2008r2sp1?
      windows_server? && self['platform_version'] == '6.1.7601'
    end

    #: () -> bool
    def windows2012?
      windows_server? && self['platform_version'].start_with?('6.2')
    end

    #: () -> bool
    def windows2012r2?
      windows_server? && self['platform_version'].start_with?('6.3')
    end

    #: () -> bool
    def windows2016?
      windows_server? && self['platform_version'] == '10.0.14393'
    end

    #: () -> bool
    def windows2019?
      windows_server? && self['platform_version'] == '10.0.17763'
    end

    #: () -> bool
    def windows2022?
      windows_server? && self['platform_version'] == '10.0.20348'
    end

    #: () -> bool
    def windows2025?
      windows_server? && self['platform_version'] == '10.0.26100'
    end

    # from https://en.wikipedia.org/wiki/Windows_10_version_history
    #: () -> bool
    def windows1903?
      windows? && self['platform_version'] == '10.0.18362'
    end

    #: () -> bool
    def windows1909?
      windows? && self['platform_version'] == '10.0.18363'
    end

    #: () -> bool
    def windows2004?
      windows? && self['platform_version'] == '10.0.19041'
    end

    #: () -> bool
    def windows20h2?
      windows? && self['platform_version'] == '10.0.19042'
    end

    #: () -> bool
    def windows21h1?
      windows? && self['platform_version'] == '10.0.19043'
    end

    #: () -> bool
    def windows21h2?
      windows? && self['platform_version'] == '10.0.19044'
    end

    #: () -> bool
    def windows2012_or_newer?
      windows_server? && self._self_version >= self._canonical_version('6.2')
    end

    #: () -> bool
    def windows2012r2_or_newer?
      windows_server? && self._self_version >= self._canonical_version('6.3')
    end

    #: () -> bool
    def windows2016_or_newer?
      windows_server? &&
        self._self_version >= self._canonical_version('10.0.14393')
    end

    #: () -> bool
    def windows2019_or_newer?
      windows_server? &&
        self._self_version >= self._canonical_version('10.0.17763')
    end

    #: () -> bool
    def windows2022_or_newer?
      windows_server? &&
        self._self_version >= self._canonical_version('10.0.20348')
    end

    #: () -> bool
    def windows2025_or_newer?
      windows_server? &&
        self._self_version >= self._canonical_version('10.0.26100')
    end

    #: () -> bool
    def windows2012_or_older?
      windows_server? &&
        self._self_version < self._canonical_version('6.3')
    end

    #: () -> bool
    def windows2012r2_or_older?
      windows_server? &&
        self._self_version < self._canonical_version('6.4')
    end

    #: () -> bool
    def windows2016_or_older?
      windows_server? &&
        self._self_version <= self._canonical_version('10.0.14393')
    end

    #: () -> bool
    def windows2019_or_older?
      windows_server? &&
        self._self_version <= self._canonical_version('10.0.17763')
    end

    #: () -> bool
    def windows2022_or_older?
      windows_server? &&
        self._self_version <= self._canonical_version('10.0.20348')
    end

    #: () -> bool
    def windows2025_or_older?
      windows_server? &&
        self._self_version <= self._canonical_version('10.0.26100')
    end

    #: () -> bool
    def aristaeos?
      return @_fb_helpers_aristaeos unless @_fb_helpers_aristaeos.nil?
      @_fb_helpers_aristaeos = self['platform'] == 'arista_eos'
    end

    #: (untyped) -> bool
    def aristaeos_version_plus?(v)
      self.aristaeos? && self.os_min_version?(v, true)
    end

    # DEPRECATED: Use aristaeos_version_plus?
    #: () -> bool
    def aristaeos_4_28_or_newer?
      self.aristaeos_version_plus?('4.28')
    end

    # DEPRECATED: Use aristaeos_version_plus?
    #: () -> bool
    def aristaeos_4_30_or_newer?
      self.aristaeos_version_plus?('4.30')
    end

    # DEPRECATED: Use aristaeos_version_plus?
    #: () -> bool
    def aristaeos_4_32_or_newer?
      self.aristaeos_version_plus?('4.32')
    end

    #: () -> bool
    def embedded?
      self.aristaeos?
    end

    #: () -> bool
    def systemd?
      ::File.directory?('/run/systemd/system')
    end

    #: () -> bool
    def freebsd?
      return @_fb_helpers_freebsd unless @_fb_helpers_freebsd.nil?
      @_fb_helpers_freebsd = self['platform_family'] == 'freebsd'
    end

    #: () -> bool
    def virtual?
      vm_systems = %w{
        bhyve
        hyperv
        kvm
        parallels
        vbox
        vmware
        xen
      }
      self['virtualization'] &&
        self['virtualization']['role'] == 'guest' &&
        vm_systems.include?(self['virtualization']['system'])
    end

    #: () -> String?
    def virtual_macos_type
      unless macos?
        Chef::Log.warn(
          'fb_helpers: node.virtual_macos_type called on non-macOS!',
        )
        return
      end
      return self['virtual_macos'] if self['virtual_macos']

      if self['hardware']['boot_rom_version'].include? 'VMW'
        virtual_type = 'vmware'
      elsif self['hardware']['boot_rom_version'].include? 'VirtualBox'
        virtual_type = 'virtualbox'
      else
        virtual_type = shell_out(
          '/usr/sbin/system_profiler SPEthernetDataType',
        ).run_command.stdout.to_s[/Vendor ID: (.*)/, 1]
        if virtual_type&.include?('0x1ab8')
          virtual_type = 'parallels'
        else
          virtual_type = 'physical'
        end
      end
      virtual_type
    end

    #: () -> bool
    def parallels?
      virtual_macos_type == 'parallels'
    end

    #: () -> bool
    def vmware?
      virtual_macos_type == 'vmware'
    end

    #: () -> bool
    def virtualbox?
      virtual_macos_type == 'virtualbox'
    end

    #: () -> bool
    def container?
      container_systems = %w{
        docker
        linux-vserver
        lxc
        openvz
        nspawn
      }
      result = (self['virtualization'] &&
        self['virtualization']['role'] == 'guest' &&
        container_systems.include?(self['virtualization']['system']))
      result.nil? ? false : result
    end

    #: () -> bool
    def vagrant?
      File.directory?('/vagrant')
    end

    #: () -> bool
    def cloud?
      self['cloud'] && !self['cloud']['provider'].nil?
    end

    #: () -> bool
    def aws?
      self.cloud? && self['cloud']['provider'] == 'ec2'
    end

    # Takes one or more AWS account IDs as strings and return true if this node
    # is in any of those accounts.
    #: (*untyped) -> bool
    def in_aws_account?(*accts)
      return false if self.quiescent?
      return false unless self['ec2']

      accts.flatten!
      accts.include?(self['ec2']['account_id'])
    end

    #: () -> String
    def ohai_fs_ver
      @ohai_fs_ver ||=
        self['filesystem2'] ? 'filesystem2' : 'filesystem'
    end

    # Take a string representing a mount point, and return the
    # device it resides on.
    #: (String) -> String?
    def device_of_mount(m)
      fs = self.filesystem_data
      unless Pathname.new(m).mountpoint?
        Chef::Log.warn(
          "fb_helpers: #{m} is not a mount point - I can't determine its " +
          'device.',
        )
        return nil
      end
      unless fs && fs['by_pair']
        Chef::Log.warn(
          'fb_helpers: no filesystem data so no node.device_of_mount',
        )
        return nil
      end
      fs['by_pair'].to_hash.each do |pair, info|
        # we skip fake filesystems 'rootfs', etc.
        next unless pair.start_with?('/')
        # is this our FS?
        next unless pair.end_with?(",#{m}")
        # make sure this isn't some fake entry
        next unless info['kb_size']

        return info['device']
      end
      Chef::Log.warn(
        "fb_helpers: #{m} shows as valid mountpoint, but Ohai can't find it.",
      )
      nil
    end

    #: (String, String) -> bool
    def device_formatted_as?(device, fstype)
      fs = self.filesystem_data
      if fs && fs['by_device'] && fs['by_device'][device] &&
          fs['by_device'][device]['fs_type']
        return fs['by_device'][device]['fs_type'] == fstype
      end

      false
    end

    #: (String, ?bool, ?bool) -> String?
    def resolve_dns_name(hostname, brackets = false, force_v4 = false)
      ip_addrs = Addrinfo.getaddrinfo(hostname, nil)
      ip_addrs_v4 = ip_addrs.select(&:ipv4?)
      ip_addrs_v6 = ip_addrs.select(&:ipv6?)
      if !ip_addrs_v6.empty? && !force_v4
        # Host supports IPv6, the answer has AAAA, let's go:
        v6_addr = ip_addrs_v6.map(&:ip_address).uniq[0]
        if brackets
          return "[#{v6_addr}]"
        else
          return v6_addr
        end
      elsif !ip_addrs_v4.empty?
        return ip_addrs_v4.map(&:ip_address).uniq[0]
      else
        fail SocketError, 'fb_helpers: No ipv4 addrs found for a non-v6 host'
      end
    end

    # Takes a string corresponding to a filesystem. Returns the size
    # in GB of that filesystem.
    #: (String, String) -> Float?
    def fs_value(p, val)
      key = case val
            when 'size'
              'kb_size'
            when 'used'
              'kb_used'
            when 'available'
              'kb_available'
            when 'percent'
              'percent_used'
            else
              fail "fb_helpers: Unknown FS val #{val} for node.fs_value"
            end
      fs = self.filesystem_data
      # Some things like /dev/root and rootfs have same mount point...
      if fs && fs['by_mountpoint'] && fs['by_mountpoint'][p] &&
          fs['by_mountpoint'][p][key]
        return fs['by_mountpoint'][p][key].to_f
      end

      Chef::Log.warn(
        "fb_helpers: Tried to get filesystem information for '#{p}', but it " +
        'is not a recognized filesystem, or does not have the requested info.',
      )
      nil
    end

    #: (String) -> Float?
    def fs_available_kb(p)
      self.fs_value(p, 'available')
    end

    #: (String) -> Float?
    def fs_available_gb(p)
      k = self.fs_value(p, 'available')
      if k
        return k / (1024 * 1024)
      end

      nil
    end

    #: (String) -> Float?
    def fs_size_kb(p)
      self.fs_value(p, 'size')
    end

    #: (String) -> Float?
    def fs_size_gb(p)
      k = self.fs_size_kb(p)
      if k
        return k / (1024 * 1024)
      end

      nil
    end

    #: () -> bool
    def efi?
      File.directory?('/sys/firmware/efi')
    end

    #: () -> bool
    def coreboot?
      File.directory?('/sys/firmware/vpd') ||
        self['dmi']['bios']['vendor'] == 'coreboot'
    end

    #: () -> bool
    def aarch64?
      return @_fb_helpers_aarch64 unless @_fb_helpers_aarch64.nil?
      @_fb_helpers_aarch64 = self['kernel']['machine'] == 'aarch64'
    end

    #: () -> bool
    def x64?
      return @_fb_helpers_x64 unless @_fb_helpers_x64.nil?
      @_fb_helpers_x64 = self['kernel']['machine'] == 'x86_64'
    end

    #: () -> bool
    def cgroup_mounted?
      fs = self.filesystem_data
      fs && fs['by_mountpoint'] &&
        fs['by_mountpoint'].include?('/sys/fs/cgroup')
    end

    #: () -> bool
    def cgroup1?
      cgroup_mounted? && self.filesystem_data['by_mountpoint'][
        '/sys/fs/cgroup']['fs_type'] != 'cgroup2'
    end

    #: () -> bool
    def cgroup2?
      cgroup_mounted? && self.filesystem_data['by_mountpoint'][
        '/sys/fs/cgroup']['fs_type'] == 'cgroup2'
    end

    #: (Integer) -> Integer
    def get_flexible_shard(shard_size)
      @flexible_shard_value ||= {}
      @flexible_shard_value[shard_size] ||=
        if self['shard_seed']
          self['shard_seed'] % shard_size
        else
          # backwards compat for Facebook until
          # https://github.com/chef/ohai/pull/877 is out
          self['fb']['shard_seed'] % shard_size
        end
      @flexible_shard_value[shard_size]
    end

    #: (Integer, ?String) -> Integer
    def get_seeded_flexible_shard(shard_size, string_seed = '')
      Digest::MD5.hexdigest(self['fqdn'] + string_seed)[0...7].to_i(16) %
        shard_size
    end

    #: () -> Integer
    def get_shard
      self.get_flexible_shard(100)
    end

    #: (Integer, Integer) -> bool
    def in_flexible_shard?(shard_threshold, shard_size)
      self.get_flexible_shard(shard_size) <= shard_threshold
    end

    #: (Integer) -> bool
    def in_shard?(shard_threshold)
      @in_shard ||= self.get_flexible_shard(100)
      @in_shard <= shard_threshold
    end

    #: (Integer) -> Integer
    def _timeshard_value(duration)
      # The timeshard will be the number of seconds into the duration.
      duration == 0 ? duration : self.get_flexible_shard(duration)
    end

    #: (String, String) -> Hash[String, Integer]
    def timeshard_parsed_values(start_time, duration)
      # Validate the start_time string matches our prescribed format.
      st = FB::Helpers.parse_timeshard_start(start_time)

      # Coerce duration into acceptable format
      duration = FB::Helpers.parse_timeshard_duration(duration)

      # The timeshard will be the number of seconds into the duration.
      time_shard = self._timeshard_value(duration)

      # The time threshold is the sum of the start time and time shard.
      time_threshold = st + time_shard
      Chef::Log.debug(
        "fb_helpers: timeshard start time: #{start_time}, " +
        "time threshold: #{Time.at(time_threshold)}",
      )

      {
        'start_time' => st,
        'duration' => duration,
        'time_threshold' => time_threshold,
      }
    end

    #: (String, String, ?Integer) -> bool
    def in_timeshard?(start_time, duration, stack_depth = 1)
      # Parse all of our values and
      vals = self.timeshard_parsed_values(start_time, duration)
      st = vals['start_time']
      duration = vals['duration']
      time_threshold = vals['time_threshold']

      # If the current time is greater than the threshold then the node will be
      # within the threshold of time as defined by the start time and duration,
      # and will return true.
      curtime = Time.now.tv_sec

      if curtime > st + duration
        FB::Helpers.warn_to_remove(stack_depth + 1)
      end
      curtime >= time_threshold
    end

    # This method allows you to conditionally shard chef resources
    # @param threshold [Fixnum] An integer value that you are sharding up to.
    # @yields The contents of the ruby block if the node is in the shard.
    # @example
    #  This will log 'hello' during the chef run for all nodes <= shard 5
    #   node.shard_block(5) do
    #     log 'hello' do
    #       level :info
    #     end
    #   end
    #: (Integer) ?{ (untyped) -> untyped } -> untyped
    def shard_block(threshold, &block)
      yield block if block_given? && in_shard?(threshold)
    end

    #: (String) -> bool
    def shard_over_a_week_starting(start_date)
      in_shard?(rollout_shard(start_date))
    end

    #: (String) -> bool
    def shard_over_a_week_ending(end_date)
      start_date = Date.parse(end_date) - 7
      in_shard?(rollout_shard(start_date.to_s))
    end

    # Shard range is 0-99
    #: (String) -> untyped
    def rollout_shard(start_date)
      rollout_map = [
        1,
        10,
        25,
        50,
        99,
      ]
      rd = Date.parse(start_date)

      # Now we use today as an index into the rollout map, except we have to
      # discount weekends
      today = Date.today
      numdays = (today - rd).to_i
      num_weekend_days = 0
      (0..numdays).each do |i|
        t = rd + i
        if t.saturday? || t.sunday?
          num_weekend_days += 1
        end
      end

      # Subtract that from how far into the index we go
      numdays -= num_weekend_days

      # Return -1 because in_shard?() does a >= comparison to shard number
      if numdays < 0
        return -1
      end

      Chef::Log.debug(
        "fb_helpers: rollout_shard: days into rollout: #{numdays}",
      )

      if numdays >= rollout_map.size
        FB::Helpers.warn_to_remove(3)
        shard = 99
      else
        shard = rollout_map[numdays]
      end
      Chef::Log.debug(
        "fb_helpers: rollout_shard: rollout_shard: #{shard}",
      )
      return shard
    end

    #: () -> bool
    def firstboot_os?
      # this has to work even when we fail early on so we can call this from
      # broken runs in handlers
      return @_firstboot_os unless @_firstboot_os.nil?
      @_firstboot_os = self['fb_init']['firstboot_os']
    rescue StandardError
      prefix = macos? ? '/var/root' : '/root'
      @_firstboot_os = File.exist?(File.join(prefix, 'firstboot_os'))
    end

    #: () -> bool
    def firstboot_tier?
      # this has to work even when we fail early on so we can call this from
      # broken runs in handlers
      return @_firstboot_tier unless @_firstboot_tier.nil?
      @_firstboot_tier = self['fb_init']['firstboot_tier']
    rescue StandardError
      prefix = macos? ? '/var/root' : '/root'
      @_firstboot_tier = File.exist?(File.join(prefix, 'firstboot_tier'))
    end

    #: () -> bool
    def firstboot_any_phase?
      self.firstboot_os? || self.firstboot_tier?
    end

    # is this device a SSD?  If it's not rotational, then it's SSD
    # expects a short device name, e.g. 'sda', not '/dev/sda', not '/dev/sda3'
    #: (String) -> bool
    def device_ssd?(device)
      unless self['block_device'][device]
        fail "fb_helpers: Device '#{device}' passed to node.device_ssd? " +
             "doesn't appear to be a block device!"
      end
      self['block_device'][device]['rotational'] == '0'
    end

    #: () -> bool
    def root_compressed?
      fs = self.filesystem_data
      fs && fs['by_mountpoint'] && fs['by_mountpoint']['/'] &&
        !fs['by_mountpoint']['/']['mount_options'].
          grep(/compress(-force)?=zstd/).empty?
    end

    #: () -> bool
    def root_btrfs?
      fs = self.filesystem_data
      fs && fs['by_mountpoint'] && fs['by_mountpoint']['/'] &&
        fs['by_mountpoint']['/']['fs_type'] == 'btrfs'
    end

    #: () -> bool
    def solo?
      Chef::Config[:solo] || Chef::Config[:local_mode]
    end

    #: () -> String
    def root_user
      @root_user ||= value_for_platform(
        'windows' => { 'default' => 'Administrator' },
        'default' => 'root',
      )
    end

    #: () -> String
    def root_group
      # rubocop:disable Chef/Correctness/InvalidPlatformValueForPlatformHelper
      # See the `macos?` method above
      @root_group ||= value_for_platform(
        %w{openbsd freebsd mac_os_x macos} => { 'default' => 'wheel' },
        'windows' => { 'default' => 'Administrators' },
        'default' => 'root',
      )
      # rubocop:enable Chef/Correctness/InvalidPlatformValueForPlatformHelper
    end

    #: () -> bool
    def quiescent?
      # if this is set, we're trying to be small and anonymous
      File.exist?('/root/quiesce')
    end

    # On Linux and Mac, as of Chef 13, FS and FS2 were identical
    # and in Chef 14, FS2 is dropped.
    #
    # For FreeBSD and other platforms, they become identical in late 15
    # and FS2 is dropped in late 16
    #
    # So we always try 2 and fail back to 1 (if 2 isn't around, then 1
    # is the new format)
    #
    # This will return modern filesystem data, where it exists *if* it exists.
    # Otherwise it will fail
    #: () -> untyped
    def filesystem_data
      self['filesystem2'] || self['filesystem']
    end

    # returns the version-release of an rpm installed, or nil if not present
    #: (String) -> String?
    def rpm_version(name)
      if (self.centos? && !self.centos_version?(7)) || self.fedora? || self.redhat_min_version?(8) ||
          self.oracle_min_version?(8) || self.almalinux_min_version?(8) || self.aristaeos_4_30_or_newer?
        # returns epoch.version
        v = Chef::Provider::Package::Dnf::PythonHelper.instance.
            package_query(:whatinstalled, name).version
        unless v.nil?
          v.split(':')[1]
        end
      elsif self.centos_version?(7) &&
        (FB::Version.new(Chef::VERSION) > FB::Version.new('14'))
        # returns epoch.version.arch
        v = Chef::Provider::Package::Yum::PythonHelper.instance.
            package_query(:whatinstalled, name).version
        unless v.nil?
          v.split(':')[1]
        end
      else
        # return version
        Chef::Provider::Package::Yum::YumCache.instance.
          installed_version(name)
      end
    end

    # Returns the version-release of an rpm installed, or nil if not present,
    # read from the package snapshot ohai took at the start of the run.
    #
    # Unlike `rpm_version` this does not follow changes made to the rpm
    # database during the run, but it also does not talk to the package
    # manager. The first `rpm_version` call in a run has to build the whole
    # package manager cache, which is expensive, so prefer this whenever a
    # snapshot is good enough - see the `rpm_version` entry in the README.
    #: (String) -> String?
    def rpm_version_from_ohai(name)
      pkg = self['packages']&.dig(name)
      return nil unless pkg && pkg['version']

      [pkg['version'], pkg['release']].compact.reject(&:empty?).join('-')
    end

    #: () -> String
    def selinux_mode
      self['selinux']['status']['current_mode'] || 'unknown'
    end

    #: () -> String?
    def selinux_policy
      self['selinux']['status']['loaded_policy_name']
    end

    #: () -> bool
    def selinux_enabled?
      self['selinux']['status']['selinux_status'] == 'enabled'
    end

    #: () -> String
    def host_chef_base_path
      if ChefUtils.windows?
        File.join('C:', 'chef')
      else
        File.join('/var', 'chef')
      end
    end

    #: () -> String
    def solo_chef_base_path
      if ChefUtils.windows?
        File.join('C:', 'chef', 'solo')
      else
        File.join('/opt', 'chef-solo')
      end
    end

    #: () -> String
    def chef_base_path
      if self.solo?
        self.solo_chef_base_path
      else
        self.host_chef_base_path
      end
    end

    #: () -> bool
    def taste_tester_mode?
      Chef::Config[:mode] == 'taste-tester'
    end

    # Safely dig through the node's attributes based on the specified `path`,
    # with the option to provide a default value
    # in the event the key does not exist.
    #
    # @param path [required] [String] A string representing the path to search
    # for the key.
    # @param delim [opt] [String] A character that you will split the path on.
    # @param default [opt] [Object] An object to return if the key is not found.
    # @return [Object] Returns an arbitrary object in the event the key isn't
    # there.
    # @note Returns nil by default
    # @note Returns the default value in the event of an exception
    # @example
    #  irb> node.default.awesome = 'yup'
    #  => "yup"
    #  irb> node.attr_lookup('awesome/not_there')
    #  => nil
    #  irb> node.attr_lookup('awesome')
    #  => "yup"
    #  irb> node.override.not_cool = 'but still functional'
    #  => "but still functional"
    #  irb> node.attr_lookup('not_cool')
    #  => "but still functional"
    #  irb> node.attr_lookup('default_val', default: 'I get this back anyway')
    #  => "I get this back anyway"
    #  irb> node.automatic.a.very.deeply.nested.value = ':)'
    #  => ":)"
    #  irb> node.attr_lookup('a/very/deeply/nested/value')
    #  => ":)"
    # Path is untyped: String flowing into inject types location as
    # Chef::Node, whose #attribute? is undeclared.
    #: (untyped, ?delim: String, ?default: untyped) -> untyped
    def attr_lookup(path, delim: '/', default: nil)
      return default if path.nil?

      node_path = path.split(delim)
      # implicit-begin is a function of ruby2.5 and later, but we still
      # support 2.4, so.... until then
      node_path.inject(self) do |location, key|
        if key.respond_to?(:to_s) && location.respond_to?(:attribute?)
          location.attribute?(key.to_s) ? location[key] : default
        else
          default
        end
      end
    end

    #: () -> String
    def default_package_manager
      cls = Chef::ResourceResolver.resolve(:package, :node => self)
      if cls
        m = cls.to_s.match(/Chef::Resource::(\w+)Package/)
        if m[1]
          m[1] == 'FbDnf' ? 'dnf' : m[1].downcase
        else
          fail "fb_helpers: unknown package manager resource class: #{cls}"
        end
      else
        fail 'fb_helpers: undefined package manager resource class!'
      end
    end

    #: () -> bool
    def eth_is_affinitized?
      # we only care about ethernet MSI vectors
      # mlx is special cased because of their device naming convention
      r = /^(eth(.*[Rr]x|\d+-\d+)|mlx4-\d+@.*|mlx5_comp\d+@.*)/

      irqs = self['interrupts']['irq'].select do |_irq, v|
        v['device'] && r.match?(v['device']) &&
          v['type'] && v['type'].end_with?('MSI')
      end
      if irqs.empty?
        Chef::Log.debug(
          'fb_helpers: no eth MSI vectors found, this host does ' +
          'not need affinity',
        )
        return true
      end
      default_affinity = self['interrupts']['smp_affinity_by_cpu']
      # When all interrupts are affinitized, smp_affinity will be different
      # from the default one, and won't be global. Global technically says
      # that interrupts can be processed on all CPUs, but in reality what's
      # going to happen is that it'll *always* be processed by the lowest
      # numbered CPU, which is a problem when you have multiple IRQs in play.
      affinitized_irqs = irqs.reject do |_irq, v|
        my_affinity = v['smp_affinity_by_cpu']
        my_affinity == default_affinity ||
          my_affinity == my_affinity.select do |_cpu, is_affinitized|
            is_affinitized
          end
      end
      if irqs == affinitized_irqs
        Chef::Log.info(
          "fb_helpers: all #{irqs.size} MSI eth rx IRQs are " +
          'affinitized to CPUs.',
        )
        return true
      else
        Chef::Log.warn(
          "fb_helpers: only #{affinitized_irqs.size}/#{irqs.size} " +
          'MSI eth rx IRQs are affinitized to CPUs',
        )
        return false
      end
    end

    #: () -> untyped
    def validate_and_fail_on_dynamic_addresses
      self['network']['interfaces'].each do |if_str, if_data|
        next unless if_data['addresses']

        if_data['addresses'].each do |addr_str, addr_data|
          next unless addr_data['family'] == 'inet6'

          if Array(addr_data['tags']).include?('dynamic')
            fail "fb_helpers: interface #{if_str} has a dynamic " +
                 "address: #{addr_str}."
          end
        end
      end
    end

    #: () -> bool
    def nw_changes_allowed?
      method = self['fb_helpers']['network_changes_allowed_method']
      if method
        return method.call(self)
      else
        return @nw_changes_allowed unless @nw_changes_allowed.nil?

        @nw_changes_allowed = self.firstboot_any_phase? ||
        ::File.exist?(::FB::Helpers::NW_CHANGES_ALLOWED)
      end
    end

    # We can change interface configs if nw_changes_allowed? or we are operating
    # on a DSR VIP
    #: (String) -> bool
    def interface_change_allowed?(interface)
      method = self['fb_helpers']['interface_change_allowed_method']
      if method
        return method.call(self, interface)
      else
        return self.nw_changes_allowed? ||
          ['ip6tnl0', 'tunlany0', 'tunl0'].include?(interface) ||
          interface.match?(Regexp.new('^tunlany\d+:\d+'))
      end
    end

    #: (String) -> bool
    def interface_start_allowed?(interface)
      method = self['fb_helpers']['interface_start_allowed_method']
      if method
        return method.call(self, interface)
      else
        return self.interface_change_allowed?(interface)
      end
    end

    # Facebook-ism, put in place to avoid OSS cookbook breakage
    # It can be ignored.
    #: () -> bool
    def antlir2_build?
      false
    end

    # JSON recipes are a fairly new Chef feature (as of August 2025), and we
    # can't assume everyone is using them yet. To ensure there's no downstream breakage,
    # we'll be using this method as a way to support Chef clients that don't include the backport
    #: () -> bool
    def json_recipes_supported?
      return @json_recipes_supported unless @json_recipes_supported.nil?
      @json_recipes_supported ||= Chef::VERSION >= '19.1.53' || Chef::VERSION >= '18.7.28'
    end

    # A gate which can be used to limit dangerous code to only run during
    # provisioning or upon boot
    #: () -> bool
    def disruptable?
      @disruptable ||=
        self.firstboot_any_phase? || ENV['CHEF_BOOT_SERVICE'] == 'true'
    end

    # Given a list of files, return those that are not owned by the relevant
    # package management for this host.
    #
    # Note: When using this, if you have other filters (like, "is this in
    # my config"), use this filter last, so that you don't execute pkgmgmt
    # stuff on files you don't need to (and hopefully not at all)
    #: (Array[String]) -> Array[String]
    def files_unowned_by_pkgmgmt(files)
      # this uses the chef-utils helpers, which we should be moving towards
      # instead of the fb_helpers helpers. rpm_based is obvious, debian?
      # is all debian-derived distros
      unowned_files = []
      if rpm_based?
        s = Mixlib::ShellOut.new(['/bin/rpm', '-qf'] + files).run_command
        unless s.exitstatus == 0
          s.stdout.split("\n").each do |line|
            m = /file (.*) is not owned by any package/.match(line.strip)
            next unless m
            unowned_files << m[1]
          end
        end
      elsif debian?
        s = Mixlib::ShellOut.new(['dpkg', '-S'] + files).run_command
        unless s.exitstatus == 0
          s.stderr.split("\n").each do |line|
            m = /no path found matching pattern (.*)/.match(line.strip)
            next unless m
            unowned_files << m[1]
          end
        end
      end
      unowned_files
    end

    #: () -> bool
    def domain_controller?
      windows? && (
        self['kernel']['os_info']['product_type'] == 2 ||
        [4, 5].include?(self['kernel']['cs_info']['domain_role'])
      )
    end
  end
end
