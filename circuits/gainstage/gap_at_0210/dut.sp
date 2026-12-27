* Analog Circuits SKY130, analogtobi_0210. See docs/source-audit.md.
.subckt gap_at_0210 vdd vin1 vout1 vss
R1 vss vin1 10k
R2 vout1 vdd 10k
${prefix}3 vout1 vin1 vss vss ${nmos} ${width}
${prefix}4 vin1 vout1 vdd vdd ${pmos} ${mir}
.ends gap_at_0210
