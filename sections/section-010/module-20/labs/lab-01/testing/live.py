# The lab's own checks. check.py runs this file with wants(), answers(),
# require_file(), exists() and read() defined.
REPORT = WORKSPACE + '/report.txt'
STATE = '/var/lib/astrona-lab/services'
LOG = '/var/lib/telemetry/received.log'


def lab_value(key):
    """A value the setup chose for this attempt."""
    value = answers(STATE).get(key)
    assert value, 'The lab state is missing; end the lab and start it again'
    return value


def report(key):
    require_file(REPORT)
    value = answers(REPORT).get(key)
    assert value, 'report.txt has no ' + key + '= line'
    return value


if wants('tcp-port'):
    assert report('tcp') == lab_value('tcp'), \
        'tcp= is not the TCP port the beacon service listens on'

if wants('udp-port'):
    assert report('udp') == lab_value('udp'), \
        'udp= is not the UDP port the telemetry service listens on'

if wants('beacon-code'):
    assert report('code').lower() == lab_value('code'), \
        'code= is not the code the beacon service sends'

if wants('udp-message'):
    assert exists(LOG), 'The telemetry service has no log; is it running?'
    lines = [line.strip() for line in read(LOG).splitlines()]
    assert 'scout online' in lines, \
        'The telemetry service has not received the datagram scout online'
