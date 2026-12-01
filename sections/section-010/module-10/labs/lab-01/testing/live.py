# The lab's own checks. check.py runs this file with wants(), answers(),
# require_file(), exists() and read() defined.
PORTS = WORKSPACE + '/ports.txt'
STATE = '/var/lib/astrona-lab/ports'
WELL_KNOWN = {'ssh': '22', 'dns': '53', 'http': '80', 'https': '443'}


def lab_value(key):
    """A value the setup chose for this attempt."""
    value = answers(STATE).get(key)
    assert value, 'The lab state is missing; end the lab and start it again'
    return value


def answer(key):
    require_file(PORTS)
    value = answers(PORTS).get(key)
    assert value, 'ports.txt has no ' + key + '= line'
    return value


if wants('well-known'):
    for key, port in WELL_KNOWN.items():
        assert answer(key) == port, key + '= is not the well-known port of ' + key.upper()

if wants('service-lookup'):
    assert answer('telemetry') == lab_value('telemetry'), \
        'telemetry= is not the port of scout-telemetry in /etc/services'

if wants('port-name'):
    given = answer('service').lower()
    assert given in lab_value('names').split(), \
        'service= is not the name of the port in unknown-port.txt'
