// Run: docker create --name dockertoggle-selftest --init ubuntu:24.04 sleep infinity
//      qmltestrunner -input tst_docker.qml ; docker rm -f dockertoggle-selftest
import QtQuick
import QtTest
import "dockertoggle/contents/ui"

TestCase {
    name: "Docker"
    Docker { id: docker }
    readonly property string c: "dockertoggle-selftest"

    function test_toggle() {
        tryVerify(() => docker.states[c] !== undefined, 5000)
        docker.toggle("start", c)
        tryVerify(() => !docker.busy && docker.states[c] === "running", 20000)
        docker.toggle("stop", c)
        tryVerify(() => !docker.busy && docker.states[c] === "exited", 20000)
        compare(docker.actionError, "")
        docker.toggle("start", "x'; touch pwned; '")
        tryVerify(() => !docker.busy, 5000)
        verify(docker.actionError !== "")
    }
}
