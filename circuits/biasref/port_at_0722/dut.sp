* Analog Circuits SKY130, analogtobi_0722. See docs/source-audit.md.
.subckt port_at_0722 vdd vout1 vss
${prefix}1 vdd vdd vout1 vss ${nmos} ${width}
${prefix}2 vout1 vdd vss vss ${nmos} ${mir}
.ends port_at_0722
