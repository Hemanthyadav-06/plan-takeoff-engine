// ── CONFIGURE THESE ──────────────────────────────────────────────────────────
// The site name as defined in IIS / Plesk on the target server
String iisApplicationName = "hizoconstructiondev.coolkaru.com"
// Absolute path to the site root ON the Plesk server (Plesk document root for this subdomain)
String siteRootPath       = "C:\\Inetpub\\vhosts\\coolkaru.com\\hizoconstructiondev.coolkaru.com"
// IP of the Plesk/IIS server
String targetServerIP     = "142.44.138.26"
// Git credentials ID (must have access to the repo below)
String gitCredentialsId   = "fnx_jenkins"
// Git repo URL and branch for this project
String gitRepoUrl         = "https://github.com/Coolkaru-Ind/HizoConstruction.git"
String gitBranch          = "main"
// ─────────────────────────────────────────────────────────────────────────────

String targetComputerName = "https://${targetServerIP}:8172/msdeploy.axd"

pipeline {
    agent any

    stages {
        stage('Clean workspace') {
            steps {
                cleanWs()
            }
        }

        stage('Git Checkout') {
            steps {
                git branch: gitBranch,
                    credentialsId: gitCredentialsId,
                    url: gitRepoUrl
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'iis_serveruser',
                                                  usernameVariable: 'USERNAME',
                                                  passwordVariable: 'PASSWORD')]) {
                    // Sync source files to the IIS site directory on the Plesk server.
                    // Skipped items are neither copied nor deleted on the server:
                    // .venv and logs (created on server), .env (maintained on server),
                    // uploads and outputs (user drawings and takeoff results).
                    bat("""
                        "C:\\Program Files (x86)\\IIS\\Microsoft Web Deploy V3\\msdeploy.exe" ^
                        -verb:sync ^
                        -source:iisApp="${WORKSPACE}" ^
                        -dest:iisApp="${iisApplicationName}",ComputerName="${targetComputerName}",UserName="%USERNAME%",Password="%PASSWORD%",AuthType="Basic" ^
                        -skip:Directory="\\.git" ^
                        -skip:Directory="\\.venv" ^
                        -skip:Directory="\\\\venv" ^
                        -skip:Directory="__pycache__" ^
                        -skip:Directory="\\\\uploads" ^
                        -skip:Directory="\\\\outputs" ^
                        -skip:File="\\.env\$" ^
                        -skip:File="\\.log\$" ^
                        -allowUntrusted
                    """.stripIndent().trim())
                }
            }
        }

        stage('Restart Service') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'iis_serveruser',
                                                  usernameVariable: 'USERNAME',
                                                  passwordVariable: 'PASSWORD')]) {
                    // Runs scripts\restart.cmd on the Plesk server via msdeploy runCommand.
                    bat("""
                        "C:\\Program Files (x86)\\IIS\\Microsoft Web Deploy V3\\msdeploy.exe" ^
                        -verb:sync ^
                        -source:runCommand="${siteRootPath}\\scripts\\restart.cmd",waitInterval=20000,waitAttempts=6 ^
                        -dest:runCommand,ComputerName="${targetComputerName}",UserName="%USERNAME%",Password="%PASSWORD%",AuthType="Basic" ^
                        -allowUntrusted
                    """.stripIndent().trim())
                }
            }
        }

        stage('Verify') {
            steps {
                // Fails the build unless this app answers. The first deploy installs packages,
                // so allow several minutes. /kb-materials exists only in this application.
                bat 'curl.exe --fail --silent --show-error --retry 30 --retry-delay 15 https://hizoconstructiondev.coolkaru.com/kb-materials'
            }
        }
    }

    post {
        success { echo 'Deployment complete.' }
        failure { echo 'Deployment failed - see console output above.' }
    }
}
