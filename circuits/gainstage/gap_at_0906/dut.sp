* Analog Circuits SKY130, analogtobi_0906. See docs/source-audit.md.
.subckt gap_at_0906 vdd vin1 vout1 vss
${prefix}1 n6 n4 vdd vdd ${pmos} ${mir}
${prefix}2 n4 n4 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 n4 vss vss ${nmos} ${width}
${prefix}4 n5 n4 vss vss ${nmos} ${width}
${prefix}5 n4 n4 vss vss ${nmos} ${width}
${prefix}6 vdd vin1 n5 vss ${nmos} ${width}
${prefix}7 n6 n7 n5 vss ${nmos} ${width}
${prefix}8 vdd n6 vout1 vdd ${nmos} ${width}
R9 vss n7 10k
R10 n7 vout1 10k
.ends gap_at_0906
