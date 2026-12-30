import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class AndroidUpdatePolicyTest(unittest.TestCase):
    def test_actual_android_policy_guards(self):
        root = Path(__file__).resolve().parents[2]
        java_home = Path(os.environ.get('JAVA_HOME', '/Library/Java/JavaVirtualMachines/amazon-corretto-17.jdk/Contents/Home'))
        javac = str(java_home / 'bin/javac') if (java_home / 'bin/javac').exists() else shutil.which('javac')
        java = str(java_home / 'bin/java') if (java_home / 'bin/java').exists() else shutil.which('java')
        self.assertTrue(javac and java, 'JDK17 is required for native update-policy checks')
        with tempfile.TemporaryDirectory(prefix='homeboard-update-policy-') as output:
            subprocess.run([javac, '-d', output,
                            str(root / 'android/app/src/main/java/com/homeboard/homeboard_flutter/UpdatePolicy.java'),
                            str(root / 'android/app/src/main/java/com/homeboard/homeboard_flutter/BackupPolicy.java'),
                            str(root / 'android/app/src/testHost/java/com/homeboard/homeboard_flutter/UpdatePolicyChecks.java')], check=True, capture_output=True)
            result = subprocess.run([java, '-ea', '-cp', output,
                                     'com.homeboard.homeboard_flutter.UpdatePolicyChecks'], check=True, capture_output=True, text=True)
            self.assertIn('guards passed', result.stdout)
