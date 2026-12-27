* Analog Circuits SKY130, analogtobi_0140. See docs/source-audit.md.
.subckt gap_at_0140 vb1 vdd vin1 vout1 vss
C1 n6 n5 1p
R2 vdd n5 10k
R3 vdd n6 10k
${prefix}4 n5 vin1 vss vss ${nmos} ${width}
${prefix}5 vdd n6 vout1 vss ${nmos} ${mir}
${prefix}6 vout1 vb1 vss vss ${nmos} ${mir}
.ends gap_at_0140
