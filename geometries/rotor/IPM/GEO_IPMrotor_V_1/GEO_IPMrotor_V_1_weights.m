

function [srf, regions, boundaries, params, magnetization] = GEO_IPMrotor_V_1_weights (params)
    arguments
        params.preview = true;
        params.POLES = 4;
        params.Symmetry = 4;
        params.REFINEMENT = [1, 0, 3, 0, 1];
    
        params.RRO = 50e-3;             % Rotor Radius Outer
        params.RRI = 14.55e-3;          % Rotor Radius Inner
        params.RAG = 50.5e-3;           % Radius Air Gap
    
        params.DMAG = 30e-3;            % Distance Magnet Positioning 
        params.LSLIT1 = 6.4e-3;         % Air Slit Positioning
        params.LSLIT2 = 4.3e-3;         % Air Slit Positioning
        params.DSLIT5 = 1.0e-3;         % Air Slit Positioning
        params.DSLIT6 = 2.0e-3;         % Air Slit Positioning
        params.MA = 150;                % Magnet opening Angle
        params.MH = 4.0e-3;             % Magnet Height
        params.MW = 22.0e-3;            % Magnet Width
        params.RA1 = 144.2;             % Air Slit Angle 1
        params.RA2 = 166.0;             % Air Slit Angle 2
        params.RF = 0.2e-3;             % Radius Fillets 
        params.RS = 1.0e-3;             % Rotor Iron Slit thickness
        params.RW2 = 1.0e-3;            % Air Slit Positioning
        params.RW3 = 1.0e-3;            % Air Slit Positioning
        params.RW4 = 1.0e-3;            % Air Slit Positioning
        params.RW5 = 1.0e-3;            % Air Slit Positioning
        params.WMAG = 4.0e-3;           % Width Magnet Positoning
        params.LumpMagnets (1,1) logical = false;
    end
    
    paramsCell = namedargs2cell(params);
    [srf, regions, boundaries, params, magnetization] = GEO_IPMrotor_V_1(paramsCell{:});
    srfFix = load('srfInit.mat').srfRotor;
    for iSrf = 1:numel(srf)
        % update coefs according to new weights
        srf(iSrf).coefs(1:3,:,:) = srf(iSrf).coefs(1:3,:,:) ./ srf(iSrf).coefs(4,:,:) .* srfFix(iSrf).coefs(4,:,:);
        % update new weights
        srf(iSrf).coefs(4,:,:) = srfFix(iSrf).coefs(4,:,:);
    end
end