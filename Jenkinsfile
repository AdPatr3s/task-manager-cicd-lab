pipeline {
    agent { label 'windows-java21-agent' }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout()
    }

    parameters {
        booleanParam(
            name: 'NOTIFY_DISCORD',
            defaultValue: false,
            description: 'Send the build result to the configured Discord channel'
        )
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Toolchain') {
            steps {
                bat 'java -version'
                bat 'mvn -version'
                bat 'git --version'
            }
        }

        stage('Build and Verify') {
            steps {
                bat 'mvn -B -ntp clean verify'
            }
        }

        stage('Generate Reports') {
            steps {
                bat 'mvn -B -ntp surefire-report:report-only'
                bat 'mvn -B -ntp jacoco:report'
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true,
                  testResults: 'target/surefire-reports/TEST-*.xml,target/failsafe-reports/TEST-*.xml'

            archiveArtifacts allowEmptyArchive: true,
                             artifacts: 'target/surefire-reports/**,target/failsafe-reports/**,target/site/**'
        }

        success {
            archiveArtifacts artifacts: 'target/task-manager-cicd-1.0.0.jar',
                             fingerprint: true
        }

        cleanup {
            script {
                if (params.NOTIFY_DISCORD) {
                    withEnv(["CI_BUILD_RESULT=${currentBuild.currentResult}"]) {
                        withCredentials([
                            string(credentialsId: 'discord-ci-webhook', variable: 'DISCORD_WEBHOOK_URL')
                        ]) {
                            powershell(script: '''
                                $ErrorActionPreference = 'Stop'
                                $payload = @{
                                    content = "Jenkins | $env:JOB_NAME | Build #$env:BUILD_NUMBER | $env:CI_BUILD_RESULT"
                                    allowed_mentions = @{ parse = @() }
                                } | ConvertTo-Json -Compress

                                try {
                                    Invoke-RestMethod -Uri "$($env:DISCORD_WEBHOOK_URL)?wait=true" `
                                        -Method Post -ContentType 'application/json' `
                                        -Body $payload -TimeoutSec 20 | Out-Null
                                } catch {
                                    throw 'Discord notification failed. Check the webhook and agent network access.'
                                }

                                Write-Host "Discord notification sent: $env:CI_BUILD_RESULT"
                            ''')
                        }
                    }
                }
            }
        }
    }
}
