* Analog Circuits SKY130, analogtobi_0057. See docs/source-audit.md.
.subckt gap_at_0057 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 vdd vin1 vout1 vss ${nmos} ${mir}
.ends gap_at_0057
