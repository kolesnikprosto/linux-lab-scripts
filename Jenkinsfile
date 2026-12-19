pipeline {
    agent any

    environment {
        PACKAGE_NAME = 'count-files'
        RPM_VERSION = '2.0'
        DEB_VERSION = '1.0.1'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'ls -la'
            }
        }

        stage('Test Script') {
            steps {
                sh '''
                    chmod +x count_files.sh
                    bash -n count_files.sh
                    bash ./count_files.sh
                '''
            }
        }

        stage('Build RPM') {
            agent {
                docker {
                    label 'agent-1'
                    image 'fedora:latest'
                    args '-u root'
                }
            }
            steps {
                sh '''
                    dnf install -y rpm-build rpmdevtools tar
                    rpmdev-setuptree
                    cp lab6/packaging/rpm/SOURCES/count-files-2.0.tar.gz ~/rpmbuild/SOURCES/
                    cp lab6/packaging/rpm/SPECS/count-files.spec ~/rpmbuild/SPECS/
                    rpmbuild -ba ~/rpmbuild/SPECS/count-files.spec
                    cp ~/rpmbuild/RPMS/noarch/*.rpm "$WORKSPACE/"
                '''
            }
        }

        stage('Build DEB') {
            agent {
                docker {
                    label 'agent-1'
                    image 'ubuntu:latest'
                    args '-u root'
                }
            }
            steps {
                sh '''
                    apt-get update
                    apt-get install -y build-essential debhelper devscripts
                    mkdir -p build
                    cp -r lab6/packaging/deb/debian build/
                    cp count_files.sh build/
                    mkdir -p build/man build/config
                    cp lab6/man/count_files.1 build/man/
                    cp lab6/config/count-files.conf build/config/
                    cd build
                    dpkg-buildpackage -us -uc -b
                    cp ../*.deb "$WORKSPACE/"
                '''
            }
        }
        stage('Test RPM Installation') {
            agent {
                docker {
                    label 'agent-1'
                    image 'oraclelinux:8'
                    args '-u root'
                }
            }
            steps {
                sh '''
                    dnf install -y rpm
                    rpm -ivh ${WORKSPACE}/count-files-*.rpm
                    count_files
                    rpm -e count-files
                '''
            }
        }

        stage('Test DEB Installation') {
            agent {
                docker {
                    label 'agent-1'
                    image 'ubuntu:latest'
                    args '-u root'
                }
            }
            steps {
                sh '''
                    apt-get update
                    dpkg -i ${WORKSPACE}/count-files_*.deb || apt-get install -f -y
                    count_files
                    apt-get remove -y count-files
                '''
            }
        }
    }

    post {
        success {
            archiveArtifacts artifacts: '*.rpm, *.deb'
            echo 'Build completed successfully!'
        }
        failure {
            echo 'Build failed!'
        }
        always {
            deleteDir()
        }
    }
}
