* Adapted from Analog Circuits SKY130. analogtobi_0932, core. See docs/blocks.md.
.subckt blk_at_0932 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vss vout1 n12 vdd ${pmos} ${mir}
${prefix}2 n11 vcm1 n12 vdd ${pmos} ${mir}
${prefix}3 n11 vcm1 n10 vdd ${pmos} ${mir}
${prefix}4 vss vout2 n10 vdd ${pmos} ${mir}
${prefix}5 n12 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 n7 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n15 vss vss ${nmos} ${width}
${prefix}12 n11 n11 vss vss ${nmos} ${width}
${prefix}13 n8 n11 vss vss ${nmos} ${width}
${prefix}14 n8 n15 vss vss ${nmos} ${width}
${prefix}15 n9 n9 n8 vss ${nmos} ${width}
${prefix}16 n13 vin2 n8 vss ${nmos} ${width}
${prefix}17 n14 vin1 n8 vss ${nmos} ${width}
${prefix}18 vout2 n9 n13 vss ${nmos} ${width}
${prefix}19 vout1 n9 n14 vss ${nmos} ${width}
.ends blk_at_0932
