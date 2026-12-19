
# Limitations

## Experimental Design

- Each configuration was evaluated using 25 test cases: five scenarios with five repetitions each.
- Ground truth was assigned based on the intended activity. S2, S3, and S4 represented simulated unauthorized access, while S1 and S5 represented legitimate user authentication mistakes.
- The main evaluation used a single source IP address (`192.168.56.20`). Tests involving multiple source IP addresses were checked separately using `wazuh-logtest` and were not included in the 25 main test cases or reported metrics.
- The custom correlation rule groups authentication failures using the source IP address. It does not distinguish between different MySQL accounts targeted from the same source IP.
- The threshold of five failed authentication events within 60 seconds was fixed throughout the experiment. It was not calibrated or optimized through a systematic comparison of alternative thresholds.
- The scenarios used predefined attempt intervals. S2 and S3 used approximately one-second intervals between attempts, while S4 used intervals of approximately 16 seconds to exceed the 60-second timeframe.
- The mean Detection Time of 0.421 seconds was measured from the fifth failed authentication event to the Wazuh alert in the five custom S3 runs. The supplementary duration of 4.584 seconds, measured from the first failure, also includes the 4.163-second attempt duration.

## Comparison Validity

- The baseline configuration used `mysql_log`, while the custom configuration used `syslog` to collect the MySQL error log.
- Baseline and custom tests were conducted on different days. Differences in log-format settings and test dates mean that the comparison was not fully controlled.
- The baseline findings are limited to the tested Wazuh 4.12.0 environment and its installed MySQL rules, including `0295-mysql_rules.xml`. The results do not establish that Wazuh is generally unable to detect MySQL brute-force activity.
- The reported metrics describe the specific scenarios, ground-truth classifications, and detection threshold used in this experiment. They should not be generalized to other attack patterns or environments without further testing.

## Scope

- Wazuh 4.12.0.
- MySQL Community Server 8.4.11.
- VirtualBox-based laboratory environment.
- One main attacker source IP address.
- Five predefined scenarios with five repetitions per scenario.

The experiment did not evaluate other Wazuh or MySQL versions, different log formats, distributed attacks, different target-account combinations, or production workloads.

## Future Work

- Repeat baseline and custom testing on the same day using identical log-format settings.
- Evaluate multiple frequency and timeframe combinations to investigate the effect of threshold selection.
- Test distributed authentication attempts using multiple source IP addresses.
- Evaluate detection behavior when attempts target different MySQL accounts.
- Test different authentication-attempt intervals and additional attack patterns.
- Ensure equivalent event-archive collection for both configurations to support more detailed alert-level comparisons.
