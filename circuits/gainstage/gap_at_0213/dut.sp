* Analog Circuits SKY130, analogtobi_0213. See docs/source-audit.md.
.subckt gap_at_0213 vb1 vdd vin1 vout1 vss
R1 vin1 vdd 10k
R2 vss vout1 10k
${prefix}3 vin1 vb1 vout1 vss ${nmos} ${width}
${prefix}4 vdd vin1 vout1 vss ${nmos} ${mir}
.ends gap_at_0213
