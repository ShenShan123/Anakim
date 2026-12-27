* Analog Circuits SKY130, analogtobi_0690. See docs/source-audit.md.
.subckt gap_at_0690 vb1 vdd vin1 vout1 vss
R1 n5 vin1 10k
R2 vout1 vdd 10k
${prefix}3 n6 n5 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 n6 vss ${nmos} ${mir}
C5 vout1 vss 1p
.ends gap_at_0690
