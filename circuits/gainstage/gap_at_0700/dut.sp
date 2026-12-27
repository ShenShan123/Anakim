* Analog Circuits SKY130, analogtobi_0700. See docs/source-audit.md.
.subckt gap_at_0700 ib1 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
R1 n11 vin2 10k
R2 vin1 n10 10k
R3 vdd vout2 10k
R4 vdd vout1 10k
${prefix}5 n12 n11 ib1 vss ${nmos} ${width}
${prefix}6 n9 n10 ib1 vss ${nmos} ${mir}
${prefix}7 vout2 vb2 n12 vss ${nmos} ${mir}
${prefix}8 vout1 vb1 n9 vss ${nmos} ${mir}
C9 vss vout1 1p
C10 vss vout2 1p
.ends gap_at_0700
