* Adapted from Analog Circuits SKY130. analogtobi_0878, core. See docs/blocks.md.
.subckt blk_at_0878 ib1 ib2 ib3 ib4 vdd vin1 vout1 vss
${prefix}1 n8 vout1 ib3 vdd ${pmos} ${mir}
${prefix}2 n10 vin1 ib3 vdd ${pmos} ${mir}
${prefix}3 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}4 ib1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 vss ib1 n9 vdd ${pmos} ${mir}
${prefix}6 vss ib1 n11 vdd ${pmos} ${mir}
${prefix}7 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n10 vss vss ${nmos} ${width}
${prefix}10 ib4 n8 vss vss ${nmos} ${width}
${prefix}11 n10 n8 vss vss ${nmos} ${width}
${prefix}12 n8 n8 vss vss ${nmos} ${width}
${prefix}13 vdd ib4 n10 vss ${nmos} ${width}
${prefix}14 vdd ib4 n8 vss ${nmos} ${width}
${prefix}15 n9 vout1 ib2 vss ${nmos} ${width}
${prefix}16 n11 vin1 ib2 vss ${nmos} ${width}
C17 vout1 n10 1p
C18 n11 vout1 1p
.ends blk_at_0878
