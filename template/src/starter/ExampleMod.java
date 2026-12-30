package starter;

import io.github.endx.rustedfabricapi.api.RustedFabricAPIContext;
import io.github.endx.rustedfabricapi.api.RustedFabricAPIEntrypoint;

public final class ExampleMod extends RustedFabricAPIEntrypoint {
    @Override
    protected void onRustedFabricAPI(RustedFabricAPIContext context) {
        System.out.println("[RFL Starter] Example initialized.");
    }
}
