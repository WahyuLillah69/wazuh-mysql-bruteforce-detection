# MySQL Brute-Force Detection with Wazuh

![validate](https://github.com/WahyuLillah69/wazuh-mysql-bruteforce-detection/actions/workflows/validate.yml/badge.svg)

A security monitoring and detection engineering project that identifies
repeated MySQL authentication failures using a custom Wazuh decoder and
correlation rules.

This project was developed as part of an academic research project and
evaluated in a controlled virtual machine lab.

Under the final experimental design, 25 test cases were evaluated per configuration across five scenarios with five repetitions each. The custom mechanism generated brute-force alerts in 5 of 15 attack runs (Detection Rate: 33.33%) and produced false positives in 5 of 10 non-attack runs (False Positive Rate: 50%). The mean Detection Time was 0.421 seconds, measured from the fifth failed authentication event recorded in the MySQL error log to the Wazuh alert. The baseline configuration generated no brute-force alerts across 15 attack runs (Detection Rate: 0%) or 10 non-attack runs (False Positive Rate: 0%), although individual authentication failures were detected.

> **Scope:** Authorized security testing in an isolated lab environment only.
> This repository is a research prototype, not a production-ready security solution.

## Objectives

- Parse MySQL authentication failure logs using a custom Wazuh decoder.
- Extract the source username and IP address from relevant log events.
- Detect repeated authentication failures using custom Wazuh rules.
- Compare built-in Wazuh detection (baseline) against the custom mechanism.
- Evaluate detection rate, false positive rate, and detection time.

## Lab Architecture

The lab consists of three virtual machines:

| Component | IP address | Role |
|---|---|---|
| Kali Linux | `192.168.56.20` | Attack simulation |
| MySQL Server | `192.168.56.30` | Authentication log source |
| Wazuh Server | `192.168.56.10` | Log analysis and alert generation |

The Wazuh Agent collects the configured MySQL log and forwards events
to the Wazuh Manager for decoding and rule evaluation.

See [lab setup notes](lab-setup/setup-notes.md) for environment details.

## Detection Logic

### Custom Decoder

The decoder recognizes the pattern `Access denied for user` and extracts:

- `srcuser`: the MySQL username associated with the failed authentication.
- `srcip`: the source IP address associated with the event.

Configuration: `decoders/mysql_custom_decoders.xml`

### Custom Rules

| Rule ID | Level | Purpose |
|---|---:|---|
| `100200` | 5 | Identify an individual authentication failure |
| `100201` | 10 | Detect five matching failures within 60 seconds from the same source IP |

The threshold is the operational definition of a brute-force pattern
used in this experiment. It is not a universal definition for every environment.

Configuration: `rules/mysql_custom_rules.xml`

## Experimental Results

The thesis experiment evaluated 25 test cases per configuration: five
scenarios (S1–S5) with five repetitions each.

| Scenario | Failed logins per run | Ground truth | Purpose |
| -------- | --------------------- | ------------ | ------- |
| S1 | 1 | Non-attack | Single failed login |
| S2 | 4 | Attack | Simulated unauthorized access, below the frequency threshold |
| S3 | 5 within ≤ 60 s | Attack | Meets the correlation threshold |
| S4 | 5 over > 60 s (≈ 64 s) | Attack | Exceeds the timeframe |
| S5 | 5 within ≤ 60 s | Non-attack | Legitimate user mistyping credentials |

Ground truth is assigned from the purpose of each scenario, independent of
alert output or rule parameters.

| Metric | Baseline | Custom |
| ------ | -------- | ------ |
| Detection rate | 0% (0/15) | 33.33% (5/15) |
| False positive rate | 0% (0/10) | 50% (5/10) |
| Mean detection time (from the 5th failure) | Not defined | 0.421 s |

Detection time is measured from the fifth failed login recorded in the
MySQL error log to the Wazuh alert. Measured from the first failed login,
the mean is 4.584 s. This consists of an average interval of 4.163 s from
the first to the fifth failed login, plus 0.421 s of detection time after
the fifth failure. The first-failure-to-alert duration is reported as
supplementary data only.

The initial analysis based on the earlier experimental design is preserved
in [results/analisis-awal.md](results/analisis-awal.md) for historical
reference. It has been superseded by the final experimental results
reported above and is not used in the final thesis evaluation.

### Interpretation and Limitations

- Results apply only to the tested scenarios, thresholds (frequency 5,
  timeframe 60 s, not calibrated), and laboratory conditions.
- Baseline and custom configurations were tested on different days and used
  different log-format settings (mysql_log vs syslog).
- The main evaluation used one source IP and Wazuh 4.12.0.

See `results/comparison.md` and `docs/limitations.md` for further details.

## Repository Structure

- `decoders/`: Custom Wazuh decoder.
- `rules/`: Custom Wazuh rules.
- `lab-setup/`: Lab architecture and environment configuration.
- `tests/`: Test scenarios and sample logs.
- `results/`: Baseline and custom evaluation results, comparison, charts, and initial analysis archive.
- `docs/`: Detection logic, MITRE ATT&CK mapping, and limitations.
- `scripts/`: Validation and logtest scripts.
- `.github/workflows/`: CI workflow.

## Testing

On the Wazuh Manager in the test lab, run:

`sudo /var/ossec/bin/wazuh-logtest`

Submit a sample authentication failure from
`tests/sample-logs/mysql-auth-failure.log`.

Verify the decoded fields and matched rule. Rule `100201` requires the
configured frequency and time-window conditions to be satisfied.

To test rule `100201`, run `sudo /var/ossec/bin/wazuh-logtest` and submit all five lines from `tests/sample-logs/mysql-bruteforce-5-events.log` in the same session. The brute-force rule should match on the fifth event.

## Automated Checks

- `scripts/validate.sh` (also run by GitHub Actions): XML well-formedness,
  rule ID uniqueness and range, rule 100201 parameters, sample log shape.
- `scripts/logtest.sh`: run on a Wazuh Manager with the custom decoder and
  rules installed. Verifies that one failure triggers only rule 100200, five
  failures from one IP trigger rule 100201, and five failures from five
  different IPs do not. In CI it runs against a Wazuh Manager 4.12.0
  installed on the GitHub runner; it can also be run manually on a lab
  Wazuh Manager.

## Limitations

- The main evaluation used one source IP.
- Detection was evaluated against predefined scenarios and thresholds.
- Baseline and custom tests used different log-format settings and were
  conducted on different days.
- The results do not establish performance for every MySQL version,
  log format, attack pattern, or production environment.

## MITRE ATT&CK Mapping

- T1110: Brute Force (Credential Access)

See [docs/mitre-mapping.md](docs/mitre-mapping.md).

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## Disclaimer

Use simulation procedures only against systems you own or are explicitly
authorized to test. Do not publish passwords, tokens, or sensitive logs.
