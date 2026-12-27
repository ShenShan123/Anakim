* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_lna ip op vdd vss
${prefix}ln0 lnet6 lnet3 lnet5 vss ${nmos} ${width} M=8
${prefix}ln2 lnet1 lnet1 vss vss ${nmos} ${width} M=8
${prefix}ln1 lnet7 vdd lnet6 vss ${nmos} ${mir} M=8
Rl2 vdd lnet7 2k
Rl1 lnet1 lnet2 10k
Rl0 vdd lnet1 '10k/vb'
RLl2 lnet5 wLl2 1
Ll2 wLl2 vss 1n
RLl1 lnet2 wLl1 1
Ll1 wLl1 lnet3 5n
RLl0 vdd wLl0 1
Ll0 wLl0 lnet7 10n
Cl2 op vss 100f
Cl1 lnet7 op 10p
Cl0 ip lnet2 10p
.ends ai_lna
