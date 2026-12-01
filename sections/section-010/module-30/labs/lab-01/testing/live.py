# The lab's own checks. check.py runs this file on scout, the grading VM,
# with wants(), answers(), require_file(), command() and on_vm() defined.
REPORT = WORKSPACE + '/report.txt'
RELAY = '10.10.56.20'
PAGE = 'Relay status: online'


def relay_port():
    """The port the setup chose for relay-status in this attempt."""
    result = on_vm('relay', 'sudo cat /var/lib/astrona-lab/port')
    port = result.stdout.strip()
    assert result.returncode == 0 and port.isdigit(), \
        'scout cannot read the lab state on relay; is relay running and is SSH open?'
    return port


def report(key):
    require_file(REPORT)
    value = answers(REPORT).get(key)
    assert value, 'report.txt has no ' + key + '= line'
    return value


if wants('listen-address'):
    given = report('listen')
    assert given == '127.0.0.1:' + relay_port(), \
        'listen= is not the address and port relay-status listened on at the start'

if wants('remote-reachable'):
    port = relay_port()
    page = command(['curl', '-sS', '--max-time', '5', 'http://' + RELAY + ':' + port + '/'], success=False)
    assert page.returncode == 0, 'scout cannot connect to ' + RELAY + ' on port ' + port
    assert page.stdout.strip() == PAGE, 'The page on ' + RELAY + ':' + port + ' is not the relay-status page'

if wants('config-fixed'):
    port = relay_port()
    state = on_vm('relay', 'systemctl is-enabled relay-status; systemctl is-active relay-status; '
                           'systemctl show -p MainPID --value relay-status')
    enabled, active, main_pid = (state.stdout.split() + ['', '', ''])[:3]
    assert enabled == 'enabled', 'relay-status is not enabled on relay'
    assert active == 'active', 'relay-status is not running on relay'
    sockets = on_vm('relay', 'sudo ss -Htlnp "sport = :' + port + '"').stdout.splitlines()
    own = [line for line in sockets if 'pid=' + main_pid + ',' in line]
    assert own, 'relay-status does not listen on port ' + port + ' on relay'
    for line in own:
        address = line.split()[3].rsplit(':', 1)[0]
        assert not address.startswith('127.') and address != '[::1]', \
            'relay-status still listens on a loopback address only'
