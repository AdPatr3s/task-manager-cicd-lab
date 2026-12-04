pipeline {
    agent { label 'windows-java21-agent' }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout()
    }

    parameters {
        booleanParam(
            name: 'NOTIFY_TELEGRAM',
            defaultValue: false,
            description: 'Send the build result to the configured Telegram chat'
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
                if (params.NOTIFY_TELEGRAM) {
                    withEnv(["CI_BUILD_RESULT=${currentBuild.currentResult}"]) {
                        withCredentials([
                            string(credentialsId: 'telegram-bot-token', variable: 'TELEGRAM_BOT_TOKEN'),
                            string(credentialsId: 'telegram-chat-id', variable: 'TELEGRAM_CHAT_ID')
                        ]) {
                            powershell(script: '''
                                $ErrorActionPreference = 'Stop'
                                $payload = @{
                                    chat_id = $env:TELEGRAM_CHAT_ID.Trim()
                                    text = "Jenkins | $env:JOB_NAME | Build #$env:BUILD_NUMBER | $env:CI_BUILD_RESULT"
                                } | ConvertTo-Json -Compress

                                $uri = "https://api.telegram.org/bot$($env:TELEGRAM_BOT_TOKEN.Trim())/sendMessage"
                                try {
                                    $request = @{
                                        Uri = $uri
                                        Method = 'Post'
                                        ContentType = 'application/json; charset=utf-8'
                                        Body = [System.Text.Encoding]::UTF8.GetBytes($payload)
                                        TimeoutSec = 20
                                    }
                                    $result = Invoke-RestMethod @request
                                } catch {
                                    if ($null -ne $_.Exception.Response) {
                                        $status = [int]$_.Exception.Response.StatusCode
                                        throw "Telegram notification failed (HTTP $status). Check the bot token and chat ID."
                                    }
                                    throw 'Telegram notification failed. Check agent access to api.telegram.org.'
                                }
                                if ($result.ok -ne $true) {
                                    throw 'Telegram Bot API did not accept the notification.'
                                }

                                Write-Host "Telegram notification sent: $env:CI_BUILD_RESULT"
                            ''')
                        }
                    }
                }
            }
        }
    }
}
