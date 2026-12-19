Name:           count-files
Version:        2.0
Release:        1%{?dist}
Summary:        Bash script for filesystem analysis

License:        MIT
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch

Requires:       bash
Requires:       coreutils
Requires:       findutils

%description
A Bash script for analyzing directories.
Counts regular files and calculates their total size.
Supports extension filtering and recursive search.

%prep
%setup -q

%build
# No compilation required

%install
mkdir -p %{buildroot}%{_bindir}
install -m 755 count_files.sh %{buildroot}%{_bindir}/count_files
mkdir -p %{buildroot}%{_mandir}/man1
install -m 644 man/count_files.1 %{buildroot}%{_mandir}/man1/count_files.1
mkdir -p %{buildroot}%{_sysconfdir}
install -m 644 config/count-files.conf %{buildroot}%{_sysconfdir}/count-files.conf

%files
%{_bindir}/count_files
%{_mandir}/man1/count_files.1*
%config(noreplace) %{_sysconfdir}/count-files.conf

%changelog
* Fri Dec 18 2026 Your Name <email@example.com> - 1.0-1
- Initial package release
