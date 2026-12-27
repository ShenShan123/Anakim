* Analog Circuits SKY130, analogtobi_0142. See docs/source-audit.md.
.subckt gap_at_0142 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
R1 vdd vout1 10k
R2 vdd vout2 10k
R3 vdd n8 10k
R4 vdd n10 10k
${prefix}5 vout2 n8 n11 vss ${nmos} ${width}
${prefix}6 vout1 n10 n11 vss ${nmos} ${mir}
${prefix}7 n11 vb2 vss vss ${nmos} ${mir}
${prefix}8 n9 vb1 vss vss ${nmos} ${mir}
${prefix}9 n10 vin2 n9 vss ${nmos} ${mir}
${prefix}10 n8 vin1 n9 vss ${nmos} ${mir}
.ends gap_at_0142
