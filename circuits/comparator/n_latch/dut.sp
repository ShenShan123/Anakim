.subckt regenerator op om clk vdd
${prefix}1 op om vdd vdd ${pmos} ${width}
${prefix}2 om op vdd vdd ${pmos} ${width}
${prefix}3 op clk vdd vdd ${pmos} ${width} M=2
${prefix}4 om clk vdd vdd ${pmos} ${width} M=2
.ends regenerator

.subckt n_latch ip im rst op om vdd vss
Eclk en vss vol='v(vdd,rst)'
Rt vss bias 'rtk*1k'
${prefix}1 tail en bias vss ${nmos} ${width} M=4
${prefix}2 om ip tail vss ${nmos} ${width} M=2
${prefix}3 op im tail vss ${nmos} ${width} M=2
Xregen op om en vdd regenerator
Rp op vdd 'rlk*1k'
Rm om vdd 'rlk*1k'
Cp op vdd 'cff*1f'
Cm om vdd 'cff*1f'
.ends n_latch
