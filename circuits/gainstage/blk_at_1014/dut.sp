* Adapted from Analog Circuits SKY130. analogtobi_1014, core. See docs/blocks.md.
.subckt blk_at_1014 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n6 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vdd n7 vin2 ${nmos} ${width}
${prefix}5 vout1 vdd n7 vin1 ${nmos} ${width}
${prefix}6 n6 n6 vss vss ${nmos} ${width}
${prefix}7 n7 n6 vss vss ${nmos} ${width}
.ends blk_at_1014
