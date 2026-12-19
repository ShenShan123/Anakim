* Anakim five-transistor OTA. Terminal order D G S B.
.subckt ota_5t ip im out bias vdd vss
${prefix}1 ref ip src vss ${nmos} ${inp}
${prefix}2 out im src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 out ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
.ends ota_5t
