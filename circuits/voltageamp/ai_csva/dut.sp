* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_csva ip op vdd vss
${prefix}an0 op ip vss vss ${nmos} ${width} M=1
Ca0 op vss 1p
Ra0 vdd op 10k
.ends ai_csva
