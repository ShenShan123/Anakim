* Adapted from Analog Circuits SKY130. analogtobi_0662, core. See docs/blocks.md.
.subckt blk_at_0662 ib1 ib2 ib3 ib4 vdd vin1 vout1 vss
C1 ib4 n8 1p
${prefix}2 vdd ib4 vout1 vss ${nmos} ${width}
${prefix}3 vout1 n8 vss vss ${nmos} ${width}
${prefix}4 n9 n9 vss vss ${nmos} ${width}
${prefix}5 n8 n9 vss vss ${nmos} ${width}
${prefix}6 ib4 n8 vss vss ${nmos} ${width}
${prefix}7 vss vin1 ib2 vdd ${pmos} ${mir}
${prefix}8 vss vout1 ib3 vdd ${pmos} ${mir}
${prefix}9 n8 ib2 ib1 vdd ${pmos} ${mir}
${prefix}10 n9 ib3 ib1 vdd ${pmos} ${mir}
.ends blk_at_0662
