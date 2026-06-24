component output="false" {

  property name="config";
  property name="logger";

  public any function init(required struct config, any logger="") {
    variables.config = arguments.config;
    variables.logger = arguments.logger;
    return this;
  }

}